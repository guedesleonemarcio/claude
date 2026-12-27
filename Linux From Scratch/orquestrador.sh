#!/bin/bash
# Compila a distribuição inteira, do zero, e gera a ISO instalável.
# Rodar de novo continua do pacote em que parou. Ajuda: ./orquestrador.sh --ajuda
set -euo pipefail
# O "su" do Debian mantém o PATH do usuário comum, sem useradd, swapon etc.
export PATH="$PATH:/usr/local/sbin:/usr/sbin:/sbin"

RAIZ=$(dirname "$(readlink -f "$0")")
cd "$RAIZ"
source "$RAIZ/lib/comum.sh"
source <(sed 's/\r$//' "$RAIZ/config.sh")

ETAPAS=(preparo fontes cruzado temporario base suporte grafico xfce kernel sistema iso conferencia)
declare -A FASE=(
    [cruzado]=10-cruzado [temporario]=20-temporario [base]=30-base [suporte]=40-suporte
    [grafico]=50-grafico [xfce]=60-xfce [kernel]=70-kernel [sistema]=80-sistema
)
declare -A DESCRICAO=(
    [preparo]="confere a VM, instala dependências, cria usuário lfs e swap"
    [fontes]="baixa os pacotes e confere os hashes"
    [cruzado]="compilador cruzado e ferramentas temporárias (LFS cap. 5 e 6)"
    [temporario]="ferramentas adicionais já no chroot (LFS cap. 7)"
    [base]="sistema básico definitivo (LFS cap. 8)"
    [suporte]="PAM, sudo, rede, Wi-Fi, SSH, certificados, som"
    [grafico]="Xorg, Mesa com suporte a AMD, GTK"
    [xfce]="ambiente XFCE"
    [kernel]="kernel, firmware AMD e Wi-Fi"
    [sistema]="configuração, usuário, comandos e serviços"
    [iso]="squashfs, initramfs e ISO com GRUB"
    [conferencia]="confere o conteúdo da ISO"
)

SAIDA=$RAIZ/saida
export LFS=$TRABALHO/lfs
export PASTA_FONTES=$TRABALHO/fontes
LOGS=$TRABALHO/logs
MARCAS=$LFS/build/marcas        # dentro da árvore: sem árvore, sem marcas
FEITAS=$TRABALHO/etapas
LOG_GERAL=$LOGS/compilacao.log
RESUMO=$LOGS/resumo.tsv
PID_ARQ=$TRABALHO/orquestrador.pid
PAINEL_ARQ=$LOGS/painel.log      # fora da pasta do projeto, que pode ser recopiada no meio
FUNDO_ARQ=$LOGS/saida-fundo.log
ANDAMENTO_ARQ=$LOGS/andamento    # uma linha só: as porcentagens deste momento
VERBOSO=nao
FILHO=''
INICIO=$SECONDS
declare -A J_PID=() J_INICIO=() J_TAREFAS=() J_REAL=()     # pacotes em andamento ao mesmo tempo
declare -A PRONTA=() DEP=()
A_GRAVAR=() ULTIMA_GRAVACAO=0
JUNTOS=1

ajuda() {
    cat <<FIM
Uso: ./orquestrador.sh [opção]

  (sem opção)          compila tudo; se já parou antes, continua do mesmo pacote
  --fundo              o mesmo, em segundo plano (pode fechar o SSH/terminal)
  --acompanhar         mostra o andamento de uma execução em segundo plano
  --parar              interrompe a execução em andamento, sem perder o que já foi feito
  --estado             mostra quanto já foi feito em cada etapa
  --lista              lista as etapas
  --receitas           lista todos os pacotes, na ordem
  --de ETAPA           refaz a partir da etapa (cruzado, temporario e base recomeçam do zero)
  --refazer PACOTE     refaz só um pacote e a ISO, por exemplo: --refazer mesa
  --pular PACOTE       marca um pacote como feito, sem compilar
  --entrar             abre um terminal dentro do sistema em construção
  --validar [--urls]   só verifica os scripts, sem compilar nada
  --testar-iso [rapido] testa a ISO no QEMU: início, rede, XFCE, instalação, BIOS e UEFI
  --limpar             apaga a área de trabalho ($TRABALHO)
  --verboso            mostra a saída da compilação na tela
FIM
}

virar_root() {
    ((EUID == 0)) && return
    if command -v sudo >/dev/null && sudo -v 2>/dev/null; then exec sudo bash "$RAIZ/orquestrador.sh" "$@"; fi
    info "Seu usuário não pode usar o sudo. Digite a senha do root:"
    exec su -c "$(printf '%q ' bash "$RAIZ/orquestrador.sh" "$@")"
}

# --- porcentagens ---------------------------------------------------------------
# Pacotes feitos com ninja ou CMake informam o próprio progresso. Os outros são
# estimados (marcados com ~) pelo tamanho em pesos.txt e pela velocidade desta VM,
# ou pelo tempo que o mesmo pacote já levou aqui.

declare -A PESO=() TEMPO=() PESO_ETAPA=() FEITO_ETAPA=()
PESO_TOTAL=0 FEITO_TOTAL=0 SOMA_SEG=0 SOMA_PESO=0 ETAPA_ATUAL=''
PCT=0 PCT_REAL=0 PCT_SINAL=''

somar_feito() {   # somar_feito ETAPA PESO
    FEITO_ETAPA[$1]=$((${FEITO_ETAPA[$1]:-0} + $2))
    FEITO_TOTAL=$((FEITO_TOTAL + $2))
}

contar_pesos() {   # lê os pesos e o que já está pronto
    local r p e d res s feitos=$'\n'
    while read -r r p; do PESO[$r]=$p; done < <(tr -d '\r' < "$RAIZ/pesos.txt" | grep -E '^[^# ]+ [1-9][0-9]*$')
    PESO[iso]=20 PESO[conferencia]=3
    PESO_ETAPA=() FEITO_ETAPA=() PESO_TOTAL=0 FEITO_TOTAL=0 SOMA_SEG=0 SOMA_PESO=0
    if [[ -d $MARCAS ]]; then feitos+=$(cd "$MARCAS" && find . -name '*.ok' | sed 's|^\./||; s|\.ok$|.sh|')$'\n'; fi
    for e in "${ETAPAS[@]}"; do
        if [[ -n ${FASE[$e]:-} ]]; then
            while read -r r; do
                p=${PESO[$r]:-1}
                PESO_ETAPA[$e]=$((${PESO_ETAPA[$e]:-0} + p))
                [[ $feitos != *$'\n'"$r"$'\n'* ]] || somar_feito "$e" "$p"
            done < <(receitas_de "$e")
        elif [[ $e == iso || $e == conferencia ]]; then
            PESO_ETAPA[$e]=${PESO[$e]}
            if [[ -e $FEITAS/$e ]] && iso_pronta; then somar_feito "$e" "${PESO[$e]}"; fi
        fi
        PESO_TOTAL=$((PESO_TOTAL + ${PESO_ETAPA[$e]:-0}))
    done
    [[ -s $RESUMO ]] || return 0
    while IFS=$'\t' read -r d r res s _; do
        [[ $res == ok && $s =~ ^[0-9]+$ ]] || continue
        TEMPO[$r]=$s
        SOMA_SEG=$((SOMA_SEG + s)) SOMA_PESO=$((SOMA_PESO + ${PESO[$r]:-1}))
    done < "$RESUMO"
}

pct_etapa() { echo $((100 * ${FEITO_ETAPA[$1]:-0} / ${PESO_ETAPA[$1]:-1})); }

medir_pacote() {   # medir_pacote NOME LOG SEGUNDOS: atualiza PCT e PCT_SINAL
    local ult previsto a b
    ult=$(tail -c 20000 "$2" 2>/dev/null | grep -aoE '^\[ *[0-9]+(%|/[0-9]+)\]' | tail -n 1 | tr -d '[] ') || true
    a=${ult%%[%/]*} b=${ult##*[%/]}
    if [[ $ult == *% ]]; then b=100; fi
    # Contagens curtas são só passos de instalação ("[0/1] Installing files").
    if [[ -n $ult ]] && ((b >= 20 && 100 * a / b > PCT_REAL)); then PCT_REAL=$((100 * a / b)); fi
    if ((PCT_REAL > 0)); then
        PCT=$PCT_REAL PCT_SINAL=''
    else
        previsto=${TEMPO[$1]:-$((${PESO[$1]:-1} * (800 + SOMA_SEG) / (100 + SOMA_PESO)))}
        ((previsto >= 5)) || previsto=5
        if (($3 <= previsto)); then PCT=$((90 * $3 / previsto)); else PCT=$((90 + 9 * ($3 - previsto) / $3)); fi
        PCT_SINAL='~'
    fi
    ((PCT < 100)) || PCT=99
}

mostrar_andamento() {   # mostrar_andamento NOME LOG SEGUNDOS [TAREFAS]
    local peso=${PESO[$1]:-1} e=$ETAPA_ATUAL nome=${1##*/} linha
    medir_pacote "$1" "$2" "$3"
    nome=${nome%.sh}
    linha=$(printf '[%d/%d] Total %d%% | %s %d%% | %s %s%d%% | %s%s' "$POSICAO" "$TOTAL" \
        $(((100 * FEITO_TOTAL + peso * PCT) / PESO_TOTAL)) \
        "$e" $(((100 * ${FEITO_ETAPA[$e]:-0} + peso * PCT) / ${PESO_ETAPA[$e]:-1})) \
        "$nome" "$PCT_SINAL" "$PCT" "$(duracao "$3")" "${4:+, -j$4}")
    andamento "$linha"
}

andamento() {   # guarda a linha para o --acompanhar e a mostra na tela
    { printf '%s\n' "$1" > "$ANDAMENTO_ARQ"; } 2>/dev/null || true
    [[ ! -t 1 || $VERBOSO == sim ]] || na_mesma_linha "$1"
}

na_mesma_linha() {   # corta na largura da tela, senão a linha se repetiria
    local cols
    cols=$({ stty size < /dev/tty; } 2>/dev/null | cut -d' ' -f2) || true
    [[ $cols =~ ^[1-9][0-9]*$ ]] || cols=80
    printf '\r\e[K%s' "${1:0:cols-1}"
}

# --- marcas -------------------------------------------------------------------
# A marca só é gravada depois que os arquivos do pacote estão mesmo no disco: se a VM
# desligar de repente, nenhum pacote pela metade é dado como pronto. Como isso obriga
# o disco a descarregar tudo, é feito a cada 2 minutos e não a cada pacote.

marcar_pronta() {   # marcar_pronta RECEITA
    PRONTA[$1]=1
    A_GRAVAR+=("$1")
    ((SECONDS - ULTIMA_GRAVACAO < 120)) || gravar_marcas
}

gravar_marcas() {
    local r marca
    ULTIMA_GRAVACAO=$SECONDS
    ((${#A_GRAVAR[@]})) || return 0
    sync -f "$LFS/build" || true
    for r in "${A_GRAVAR[@]}"; do
        marca=$(marca_de "$r")
        mkdir -p "$(dirname "$marca")"
        echo "ok $(agora)" > "$marca"
    done
    A_GRAVAR=()
}

# --- receitas -----------------------------------------------------------------

receitas_de() { (cd "$RAIZ/receitas" && printf '%s\n' "${FASE[$1]}"/*.sh | sort); }
todas_receitas() { local e; for e in "${ETAPAS[@]}"; do [[ -z ${FASE[$e]:-} ]] || receitas_de "$e"; done; }
marca_de() { echo "$MARCAS/${1%.sh}.ok"; }
tem() { grep -q "^$2=1" "$RAIZ/receitas/$1"; }
pulados() { [[ ! -d $MARCAS ]] || grep -rl '^pulada' "$MARCAS" | sed "s|^$MARCAS/||;s|\.ok$||" | tr '\n' ' ' || true; }

achar_receita() {
    local achadas
    achadas=$(todas_receitas | grep -E "/[0-9]+-$1(\.sh)?$" || todas_receitas | grep -iF -- "$1" || true)
    [[ -n $achadas ]] || erro "nenhum pacote com o nome \"$1\". Veja: ./orquestrador.sh --receitas"
    [[ $(wc -l <<< "$achadas") == 1 ]] || erro "mais de um pacote combina; use a forma FASE/NÚMERO-NOME:"$'\n'"$achadas"
    echo "$achadas"
}

sincronizar_scripts() {
    local destino=$LFS/build/scripts f
    rm -rf "${LFS:?}/build/scripts"
    mkdir -p "$destino"
    (cd "$RAIZ" && find config.sh lib receitas sistema -type f -print0) |
    while IFS= read -r -d '' f; do
        mkdir -p "$destino/$(dirname "$f")"
        copiar_texto "$RAIZ/$f" "$destino/$f"
    done
    chmod -R u=rwX,go=rX "$destino"
}

tarefas_para() {   # tarefas_para RECEITA TENTATIVA
    local n=$NUCLEOS_TOTAL mb limite
    if tem "$1" PESADO; then
        mb=$(awk '/^MemTotal/ {print int($2/1024)}' /proc/meminfo)
        limite=$((mb / MB_POR_TAREFA_PESADA))
        ((limite < n)) && n=$limite
    fi
    (($2 == 2)) && n=$((n / 2))
    if (($2 >= 3)); then
        # Um pacote pesado com uma tarefa só levaria o dia inteiro.
        if tem "$1" PESADO; then n=$((n / 4)); else n=1; fi
    fi
    ((n < 1)) && n=1
    echo "$n"
}

mem_livre_mb() { awk '/^MemAvailable/ {print int($2/1024)}' /proc/meminfo; }

# Tamanho da pasta de trabalho na memória, ou nada se o pacote deve usar o disco.
obra_na_ram() {   # obra_na_ram RECEITA
    local soma=0 f
    [[ $OBRA_NA_RAM == sim && $1 != [78]0-* ]] || return 0
    if tem "$1" PESADO || ((${PESO[$1]:-1} > 12 || $(mem_livre_mb) < 6000)); then return 0; fi
    for f in $(sed -n 's/^FONTES=(\(.*\)).*/\1/p' "$RAIZ/receitas/$1"); do
        [[ ! -e $PASTA_FONTES/$f ]] || soma=$((soma + $(stat -c %s "$PASTA_FONTES/$f")))
    done
    ((soma > 40000000)) || echo 3G
}

matar_todos() {
    local r
    matar_filho
    for r in "${!J_PID[@]}"; do kill -KILL "${J_PID[$r]}" 2>/dev/null || true; done
    for r in "${!J_PID[@]}"; do wait "${J_PID[$r]}" 2>/dev/null || true; done
    J_PID=()
}

minutos_de_espera() {   # quanto um pacote pode ficar mudo: os pequenos, bem menos
    if tem "$1" PESADO || ((${PESO[$1]:-1} > 12)); then echo "$MINUTOS_SEM_SAIDA"
    else echo $((MINUTOS_SEM_SAIDA < 30 ? MINUTOS_SEM_SAIDA : 30)); fi
}

matar_filho() {
    [[ -n $FILHO ]] || return 0
    # --kill-child derruba junto tudo o que o pacote tiver iniciado.
    kill -KILL "$FILHO" 2>/dev/null || true
    wait "$FILHO" 2>/dev/null || true
    FILHO=''
}

# Executa uma receita e acompanha. Devolve 0, o código dela ou 124 se travou.
rodar() {   # rodar MODO RECEITA LOG TAREFAS [TAMANHO_NA_RAM]
    local modo=$1 receita=$2 log=$3 tarefas=$4 inicio=$SECONDS codigo=0 parado cauda='' volta=0 espera agora_s
    espera=$(minutos_de_espera "$receita")
    : > "$log"
    PCT_REAL=0
    NUCLEOS=$tarefas OBRA_RAM=${5:-} EM_PARALELO='' unshare --mount --pid --fork --kill-child --mount-proc \
        bash "$LFS/build/scripts/lib/entrar.sh" "$modo" "$receita" \
        < /dev/null > "$log" 2>&1 9>&- &
    FILHO=$!
    if [[ $VERBOSO == sim ]]; then tail -n +1 -f --pid="$FILHO" "$log" 9>&- & cauda=$!; fi
    while kill -0 "$FILHO" 2>/dev/null; do
        if ((volta++ % 10 == 0)); then
            mostrar_andamento "$receita" "$log" $((SECONDS - inicio)) "$tarefas"
            printf -v agora_s '%(%s)T' -1
            parado=$((agora_s - $(stat -c %Y "$log")))
            if ((parado > espera * 60)); then
                matar_filho
                echo "### sem nenhuma saída por $espera minutos: interrompido pelo orquestrador" >> "$log"
                codigo=124
                break
            fi
        fi
        sleep 0.2
    done
    if [[ -n $FILHO ]]; then wait "$FILHO" || codigo=$?; fi
    FILHO=''
    [[ -z $cauda ]] || wait "$cauda" 2>/dev/null || true
    [[ ! -t 1 || $VERBOSO == sim ]] || printf '\r\e[K'
    return "$codigo"
}

# Mesmo isolamento para os scripts da ISO, que rodam na VM e não no chroot.
rodar_na_vm() {   # rodar_na_vm SCRIPT LOG
    local codigo=0 inicio=$SECONDS volta=0
    : > "$2"
    PCT_REAL=0
    unshare --mount --pid --fork --kill-child --mount-proc bash "$1" \
        < /dev/null > >(tee "$2") 2>&1 9>&- &
    FILHO=$!
    while kill -0 "$FILHO" 2>/dev/null; do
        ((volta++ % 4)) || mostrar_andamento "$ETAPA_ATUAL" "$2" $((SECONDS - inicio))
        sleep 0.5
    done
    wait "$FILHO" || codigo=$?
    FILHO=''
    [[ ! -t 1 || $VERBOSO == sim ]] || printf '\r\e[K'
    return "$codigo"
}

anotar() {   # anotar RECEITA RESULTADO SEGUNDOS TENTATIVA TAREFAS LOG
    {
        echo
        echo "################################################################################"
        echo "# $(agora)  $1  resultado: $2  tempo: $(duracao "$3")  tentativa: $4  tarefas: $5"
        echo "################################################################################"
        cat "$6"
    } >> "$LOG_GERAL"
    [[ -s $RESUMO ]] || printf 'data\tpacote\tresultado\tsegundos\ttentativa\ttarefas\n' > "$RESUMO"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(agora)" "$1" "$2" "$3" "$4" "$5" >> "$RESUMO"
}

esperar_rede() {
    local i
    for i in {1..60}; do
        curl -sI -m 10 -o /dev/null https://static.crates.io/ && return 0
        ((i == 1)) && aviso "sem acesso à internet; aguardando a rede voltar (até 10 minutos)"
        sleep 10
    done
    return 0
}

diagnostico() {   # diagnostico LOG
    if grep -q 'No space left on device' "$1"; then echo "disco cheio"
    elif grep -qE 'Killed signal terminated|signal 9|Cannot allocate memory|out of memory|virtual memory exhausted|std::bad_alloc' "$1"; then echo "faltou memória"
    elif grep -qE 'Could not resolve host|Temporary failure in name resolution|Connection timed out|failed to download|network failure|spurious network error' "$1"; then echo "falha de rede"
    elif grep -q 'sem nenhuma saída por' "$1"; then echo "travou sem dar saída"
    else echo "erro de compilação"; fi
}

# As linhas de erro sem números nem endereços, para saber se a falha se repetiu igual.
assinatura() { { grep -aE 'error:|Error [0-9]|ERRO|FALTA:|### falhou|undefined reference|No such file' "$1" || true; } | tail -n 12 | sed -E 's/[0-9]+//g' | md5sum; }

# As linhas que explicam a parada, para a tela do --acompanhar.
motivo() { { grep -aE '^(ERRO-RECEITA|FALTA|### falhou)|error:|undefined reference' "$1" || true; } | head -n 12 | cut -c1-200; }

falha_final() {   # falha_final RECEITA LOG CAUSA
    printf '\n%sPAROU em %s: %s%s\n' "$C_ERRO" "$1" "$3" "$C_0"
    painel "PAROU em $1: $3"
    local linha
    while IFS= read -r linha; do painel "    $linha"; done < <(motivo "$2")
    echo "--- últimas linhas do log ---"
    tail -n 30 "$2"
    echo "-----------------------------"
    case $3 in
        "disco cheio")    echo "Libere espaço ou aumente o disco: $(livre_mb "$TRABALHO") MB livres em $TRABALHO." ;;
        "faltou memória") echo "Dê mais RAM à VM ou aumente MB_POR_TAREFA_PESADA em config.sh." ;;
        "falha de rede")  echo "Confira a internet da VM." ;;
    esac
    cat <<FIM

Log deste pacote:   $2
Log completo:       $SAIDA/compilacao.log

Para continuar deste ponto (nada do que já foi feito é perdido):
    ./orquestrador.sh
Se corrigiu receitas/$1, o mesmo comando já usa a versão nova.
Para seguir sem este pacote:
    ./orquestrador.sh --pular $1
FIM
    exit 1
}

concluir_receita() {   # concluir_receita RECEITA LOG SEGUNDOS TENTATIVA TAREFAS TEXTO
    local l peso=${PESO[$1]:-1}
    anotar "$1" ok "$3" "$4" "$5" "$2"
    marcar_pronta "$1"
    somar_feito "$ETAPA_ATUAL" "$peso"
    SOMA_SEG=$((SOMA_SEG + $3)) SOMA_PESO=$((SOMA_PESO + peso))
    info "$6 ${C_OK}ok${C_0} $(duracao "$3")  | $ETAPA_ATUAL $(pct_etapa "$ETAPA_ATUAL")% | total $((100 * FEITO_TOTAL / PESO_TOTAL))%"
    while read -r l; do aviso "${l#AVISO-RECEITA: }"; done < <(grep '^AVISO-RECEITA:' "$2" || true)
}

fazer_receita() {   # fazer_receita MODO RECEITA
    local modo=$1 receita=$2 marca log tent n t0 texto extra causa='' codigo ram antes='' depois
    marca=$(marca_de "$receita")
    POSICAO=$((POSICAO + 1))
    if [[ -e $marca || -n ${PRONTA[$receita]:-} ]]; then PRONTA[$receita]=1; return 0; fi
    log=$LOGS/${receita%.sh}.log
    mkdir -p "$(dirname "$marca")" "$(dirname "$log")"
    rm -f "${FEITAS:?}/iso" "${FEITAS:?}/conferencia"
    for ((tent = 1; tent <= TENTATIVAS; tent++)); do
        if (($(livre_mb "$TRABALHO") < 6000)); then
            echo "No space left on device (menos de 6 GB livres; não vale a pena começar)" > "$log"
            falha_final "$receita" "$log" "disco cheio"
        fi
        n=$(tarefas_para "$receita" "$tent")
        extra=''
        ((tent == 1)) || extra=", tentativa $tent"
        texto=$(printf '[%3d/%d] %s (-j%s%s)' "$POSICAO" "$TOTAL" "${receita%.sh}" "$n" "$extra")
        t0=$SECONDS
        codigo=0
        ram=''
        ((tent > 1)) || ram=$(obra_na_ram "$receita")
        rodar "$modo" "$receita" "$log" "$n" "$ram" || codigo=$?
        if ((codigo == 0)); then
            concluir_receita "$receita" "$log" $((SECONDS - t0)) "$tent" "$n" "$texto"
            return 0
        fi
        causa=$(diagnostico "$log")
        anotar "$receita" "falhou ($causa)" $((SECONDS - t0)) "$tent" "$n" "$log"
        cp "$log" "${log%.log}.tentativa-$tent.log"
        info "$texto ${C_ERRO}falhou${C_0}: $causa"
        # Faltou espaço só na pasta em memória: a próxima tentativa usa o disco.
        if [[ $causa == "disco cheio" ]] && { [[ -z $ram ]] || (($(livre_mb "$TRABALHO") < 6000)); }; then break; fi
        [[ $causa == "falha de rede" ]] && esperar_rede
        # O mesmo erro de compilação duas vezes, em ritmos diferentes, não é azar: insistir só gasta horas.
        depois=$(assinatura "$log")
        if [[ $causa == "erro de compilação" && $depois == "$antes" ]]; then
            info "O erro se repetiu igual; não adianta tentar de novo."
            break
        fi
        antes=$depois
    done
    if tem "$receita" OPCIONAL && [[ $causa != "disco cheio" ]]; then
        aviso "$receita é opcional: seguindo sem ele (para tentar de novo: --refazer $receita)"
        echo "pulada $(agora)" > "$marca"
        PRONTA[$receita]=1
        somar_feito "$ETAPA_ATUAL" "${PESO[$receita]:-1}"
        return 0
    fi
    falha_final "$receita" "$log" "$causa"
}

fazer_fase() {   # fazer_fase ETAPA MODO
    local r lista
    if ((JUNTOS > 1)) && grep -q "^${FASE[$1]}/" "$RAIZ/dependencias.txt" 2>/dev/null; then
        fazer_fase_junto "$1" "$2"
    else
        mapfile -t lista < <(receitas_de "$1")
        for r in "${lista[@]}"; do fazer_receita "$2" "$r"; done
    fi
    gravar_marcas
}

# --- vários pacotes ao mesmo tempo ----------------------------------------------
# Nos pacotes pequenos quase todo o tempo é do ./configure, que usa um thread só.
# dependencias.txt diz quem precisa esperar quem. Se um falhar aqui, ele é refeito
# sozinho, depois de tudo o que vem antes dele: exatamente como na ordem do livro.

ler_dependencias() {   # ler_dependencias RECEITAS...: preenche DEP
    local l e r d q antes=() soltas=()
    DEP=()
    while IFS= read -r l; do
        r=${l%%:*} e=${l%%/*}
        DEP[$r.sh]=' '
        for d in ${l#*:}; do DEP[$r.sh]+="$e/$d.sh "; done
    done < <(tr -d '\r' < "$RAIZ/dependencias.txt" | grep "^${1%%/*}/")
    for r in "$@"; do
        if [[ -z ${DEP[$r]:-} ]]; then      # receita nova: espera todas e segura as seguintes
            DEP[$r]=" ${antes[*]} "
            soltas+=("$r")
        else
            for q in "${soltas[@]}"; do DEP[$r]+="$q "; done
        fi
        antes+=("$r")
    done
}

pode_comecar() {   # todas as dependências prontas?
    local d
    for d in ${DEP[$1]}; do [[ -n ${PRONTA[$d]:-} ]] || return 1; done
}

iniciar_junto() {   # iniciar_junto MODO RECEITA TAREFAS
    local log=$LOGS/${2%.sh}.log
    mkdir -p "$(dirname "$log")"
    rm -f "${FEITAS:?}/iso" "${FEITAS:?}/conferencia"
    : > "$log"
    NUCLEOS=$3 EM_PARALELO=1 OBRA_RAM=$(obra_na_ram "$2") unshare --mount --pid --fork --kill-child --mount-proc \
        bash "$LFS/build/scripts/lib/entrar.sh" "$1" "$2" < /dev/null > "$log" 2>&1 9>&- &
    J_PID[$2]=$! J_INICIO[$2]=$SECONDS J_TAREFAS[$2]=$3 J_REAL[$2]=0
}

mostrar_juntos() {
    local r linha='' parcial=0 e=$ETAPA_ATUAL
    for r in $(printf '%s\n' "${!J_PID[@]}" | sort); do
        PCT_REAL=${J_REAL[$r]}
        medir_pacote "$r" "$LOGS/${r%.sh}.log" $((SECONDS - J_INICIO[$r]))
        J_REAL[$r]=$PCT_REAL
        parcial=$((parcial + ${PESO[$r]:-1} * PCT))
        r=${r##*/} r=${r%.sh}
        linha+=" ${r#*-} $PCT_SINAL$PCT%"
    done
    [[ -n $linha ]] || return 0
    andamento "$(printf '[%d/%d] Total %d%% | %s %d%% |%s' "$POSICAO" "$TOTAL" \
        $(((100 * FEITO_TOTAL + parcial) / PESO_TOTAL)) \
        "$e" $(((100 * ${FEITO_ETAPA[$e]:-0} + parcial) / ${PESO_ETAPA[$e]:-1})) "$linha")"
}

colher_juntos() {   # recolhe os que terminaram; os que falharam vão para FALHARAM
    local r codigo log agora_s causa segundos
    printf -v agora_s '%(%s)T' -1
    for r in "${!J_PID[@]}"; do
        log=$LOGS/${r%.sh}.log
        codigo=0
        if kill -0 "${J_PID[$r]}" 2>/dev/null; then
            (($1 % 25 == 0)) || continue
            ((agora_s - $(stat -c %Y "$log") > $(minutos_de_espera "$r") * 60)) || continue
            kill -KILL "${J_PID[$r]}" 2>/dev/null || true
            wait "${J_PID[$r]}" 2>/dev/null || true
            echo "### sem nenhuma saída por $(minutos_de_espera "$r") minutos: interrompido pelo orquestrador" >> "$log"
            codigo=124
        else
            wait "${J_PID[$r]}" || codigo=$?
        fi
        unset "J_PID[$r]"
        segundos=$((SECONDS - J_INICIO[$r]))
        [[ ! -t 1 ]] || printf '\r\e[K'
        if ((codigo == 0)); then
            POSICAO=$((POSICAO + 1))
            concluir_receita "$r" "$log" "$segundos" 1 "${J_TAREFAS[$r]}" \
                "$(printf '[%3d/%d] %s (-j%s)' "$POSICAO" "$TOTAL" "${r%.sh}" "${J_TAREFAS[$r]}")"
        else
            causa=$(diagnostico "$log")
            anotar "$r" "falhou em paralelo ($causa)" "$segundos" 0 "${J_TAREFAS[$r]}" "$log"
            cp "$log" "${log%.log}.tentativa-0.log"
            info "${r%.sh} ${C_ERRO}falhou${C_0} ao compilar junto com outros ($causa); será refeito sozinho"
            [[ $causa != "falha de rede" ]] || esperar_rede
            FALHARAM+=("$r")
        fi
    done
}

fazer_fase_junto() {   # fazer_fase_junto ETAPA MODO
    local modo=$2 r lista volta=0 limite pesado leves n
    FALHARAM=()
    mapfile -t lista < <(receitas_de "$1")
    ler_dependencias "${lista[@]}"
    for r in "${lista[@]}"; do
        if [[ -e $(marca_de "$r") ]]; then PRONTA[$r]=1; POSICAO=$((POSICAO + 1)); fi
    done
    while :; do
        colher_juntos "$volta"
        # Depois de uma falha só começa o que vem antes dela; aí ela é refeita sozinha.
        limite=''
        ((${#FALHARAM[@]} == 0)) || limite=$(printf '%s\n' "${FALHARAM[@]}" | sort | head -n 1)
        leves=() pesado=''
        for r in "${lista[@]}"; do
            [[ -z ${PRONTA[$r]:-} && -z ${J_PID[$r]:-} ]] || continue
            if [[ -n $limite && ! $r < $limite ]]; then break; fi
            pode_comecar "$r" || continue
            if tem "$r" PESADO || ((${PESO[$r]:-1} >= 20)); then pesado=${pesado:-$r}; else leves+=("$r"); fi
        done
        if ((${#leves[@]})) && (($(livre_mb "$TRABALHO") < 6000)); then
            ((${#J_PID[@]} > 0)) || { fazer_receita "$modo" "${leves[0]}"; continue; }
            leves=()
        fi
        for r in "${leves[@]}"; do
            ((${#J_PID[@]} < JUNTOS)) || break
            # Poucos na fila: cada um pode usar mais threads.
            n=$((NUCLEOS_TOTAL / (${#J_PID[@]} + ${#leves[@]})))
            ((n >= 2 * NUCLEOS_TOTAL / JUNTOS)) || n=$((2 * NUCLEOS_TOTAL / JUNTOS))
            iniciar_junto "$modo" "$r" "$n"
        done
        if ((${#J_PID[@]} == 0)); then
            if [[ -n $pesado ]]; then fazer_receita "$modo" "$pesado"; continue; fi
            if [[ -n $limite ]]; then
                fazer_receita "$modo" "$limite"
                mapfile -t FALHARAM < <(printf '%s\n' "${FALHARAM[@]}" | grep -vxF "$limite")
                continue
            fi
            # Nada rodando e nada pronto para começar: acabou, ou a lista tem um engano.
            for r in "${lista[@]}"; do [[ -n ${PRONTA[$r]:-} ]] || { fazer_receita "$modo" "$r"; continue 2; }; done
            break
        fi
        ((volta++ % 5)) || mostrar_juntos
        sleep 0.2
    done
}

# --- etapas -------------------------------------------------------------------

etapa_preparo() {
    [[ $(uname -m) == x86_64 ]] || erro "é preciso uma VM de 64 bits (x86_64)"
    grep -qi debian /etc/os-release || aviso "este sistema não é Debian; as dependências podem ter outros nomes"

    local tipo opcoes
    tipo=$(stat -f -c %T "$TRABALHO")
    case $tipo in
        ext*|xfs|btrfs|f2fs|zfs) ;;
        *) erro "$TRABALHO está em \"$tipo\". Use um disco local do Linux (mude TRABALHO em config.sh)" ;;
    esac
    opcoes=,$(findmnt -no OPTIONS -T "$TRABALHO"),
    [[ $opcoes != *,nodev,* && $opcoes != *,noexec,* && $opcoes != *,nosuid,* ]] ||
        erro "$TRABALHO está montado com nodev, noexec ou nosuid; escolha outro lugar em config.sh"

    local pacotes=(
        build-essential binutils bison gawk m4 texinfo python3 perl patch diffutils findutils
        bzip2 gzip xz-utils zstd tar file curl ca-certificates util-linux coreutils grep sed
        squashfs-tools xorriso mtools dosfstools grub-common grub-pc-bin grub-efi-amd64-bin cpio
        qemu-system-x86 ovmf openssh-client
    ) p falta=()
    for p in "${pacotes[@]}"; do
        [[ $(dpkg-query -W -f='${Status}' "$p" 2>/dev/null) == "install ok installed" ]] || falta+=("$p")
    done
    if ((${#falta[@]})); then
        info "Instalando dependências: ${falta[*]}"
        export DEBIAN_FRONTEND=noninteractive
        { apt-get -o DPkg::Lock::Timeout=300 update &&
          apt-get -o DPkg::Lock::Timeout=300 install -y --no-install-recommends "${falta[@]}"; } >> "$LOGS/preparo.log" 2>&1 ||
            { tail -n 20 "$LOGS/preparo.log"; erro "o apt falhou; log em $LOGS/preparo.log"; }
    fi
    echo 'int main(){return 0;}' > "$TRABALHO/teste.c"
    { gcc "$TRABALHO/teste.c" -o "$TRABALHO/teste" && g++ -x c++ "$TRABALHO/teste.c" -o "$TRABALHO/teste" && "$TRABALHO/teste"; } ||
        erro "o GCC da VM não funciona"
    rm -f "${TRABALHO:?}/teste" "${TRABALHO:?}/teste.c"
    unshare --mount --pid --fork --kill-child --mount-proc true || erro "unshare não funciona aqui (contêiner sem privilégios?)"

    if ! id lfs &>/dev/null; then useradd -s /bin/bash -U -m -k /dev/null lfs; fi
    setpriv --reuid=lfs --regid=lfs --init-groups test -x "$TRABALHO" ||
        erro "o usuário lfs não consegue entrar em $TRABALHO; escolha outro lugar em config.sh"

    if [[ ! -d $MARCAS ]] && (($(livre_mb "$TRABALHO") < ESPACO_MIN_GB * 1024)); then
        erro "só há $(( $(livre_mb "$TRABALHO") / 1024 )) GB livres em $TRABALHO; são necessários $ESPACO_MIN_GB GB"
    fi

    local ram swap gb=$SWAP_GB arq=$TRABALHO/swap
    ram=$(awk '/^MemTotal/ {print int($2/1024)}' /proc/meminfo)
    swap=$(awk '/^SwapTotal/ {print int($2/1024)}' /proc/meminfo)
    if [[ $gb == auto ]]; then
        gb=0
        if ((ram < 14800 && swap < 8000)); then gb=12; fi
    fi
    if ((gb == 0)) && [[ -e $arq && -z $(swapon --show=NAME --noheadings | grep -xF "$arq") ]]; then
        info "A swap temporária não é mais necessária; apagando $arq."
        rm -f "${TRABALHO:?}/swap"
    fi
    if ((gb > 0)) && [[ -z $(swapon --show=NAME --noheadings | grep -xF "$arq") ]]; then
        if [[ ! -s $arq ]]; then
            touch "$arq"
            chmod 600 "$arq"
            chattr +C "$arq" 2>/dev/null || true      # só faz efeito em btrfs
            info "Criando $gb GB de swap temporária."
            { { [[ $tipo == ext* ]] && fallocate -l "${gb}G" "$arq"; } ||
                dd if=/dev/zero of="$arq" bs=1M count=$((gb * 1024)) status=none; } && mkswap "$arq" > /dev/null ||
                rm -f "${TRABALHO:?}/swap"
        fi
        swapon "$arq" 2>/dev/null || aviso "não consegui ativar a swap temporária; seguindo sem ela"
    fi
    if ! no_virtualbox; then
        modprobe kvm_intel 2>/dev/null || modprobe kvm_amd 2>/dev/null || true
        [[ $TESTAR_NO_QEMU != sim || -w /dev/kvm ]] || aviso "sem /dev/kvm: o teste final no QEMU será pulado"
    fi
    info "Até $JUNTOS pacotes pequenos ao mesmo tempo."
    info "VM: $NUCLEOS_TOTAL threads, $ram MB de RAM, $(( $(livre_mb "$TRABALHO") / 1024 )) GB livres em $TRABALHO"
}

contar_downloads() {   # lê as linhas do baixar.sh e acrescenta a porcentagem
    local total prontos l
    total=$(lista_fontes | wc -l)
    prontos=$(lista_fontes | while read -r _ l _; do [[ ! -e $PASTA_FONTES/$l.ok ]] || echo 1; done | wc -l)
    while IFS= read -r l; do
        if [[ $l == baixado* || $l == conferido* ]] && ((prontos < total)); then prontos=$((prontos + 1)); fi
        printf '[%3d%%] %s\n' $((100 * prontos / total)) "$l"
        { echo "Baixando as fontes: $((100 * prontos / total))% ($prontos de $total)" > "$ANDAMENTO_ARQ"; } 2>/dev/null || true
    done
}

lista_fontes() { tr -d '\r' < "$RAIZ/fontes.txt" | grep -vE '^(#|$)'; }

etapa_fontes() {
    local rodada h f u
    mkdir -p "$PASTA_FONTES"
    chmod 755 "$PASTA_FONTES"
    info "Conferindo $(lista_fontes | wc -l) arquivos; os que faltarem serão baixados (2 a 3 GB na primeira vez)."
    for rodada in 1 2 3; do
        if lista_fontes | xargs -P "$DOWNLOADS_PARALELOS" -L 1 \
            bash "$LFS/build/scripts/lib/baixar.sh" "$PASTA_FONTES" 2>&1 9>&- | tee -a "$LOGS/fontes.log" | contar_downloads; then
            info "Todas as fontes estão conferidas."
            return 0
        fi
        aviso "alguns downloads falharam (rodada $rodada de 3)"
        sleep $((rodada * 10))
    done
    echo "Faltam:"
    while read -r h f u _; do
        [[ -e $PASTA_FONTES/$f.ok ]] || echo "  $f   $u"
    done < <(lista_fontes)
    erro "nem tudo foi baixado. Rode ./orquestrador.sh de novo, ou copie os arquivos para $PASTA_FONTES"
}

etapa_cruzado() {
    local i
    if [[ ! -d $MARCAS ]]; then
        mkdir -p "$LFS"/{etc,var,lib64,tools} "$LFS"/usr/{bin,lib,sbin}
        for i in bin lib sbin; do ln -sfn "usr/$i" "$LFS/$i"; done
        mkdir -p "$MARCAS"
    fi
    mkdir -p "$LFS/build/obra"
    if [[ ! -e $MARCAS/dono-root ]]; then
        chown lfs:lfs "$LFS"/{usr,usr/bin,usr/lib,usr/sbin,var,etc,tools,lib64}
        chown -R lfs:lfs "$LFS/build/obra"
    fi
    fazer_fase cruzado cruzado
}

etapa_temporario() {
    if [[ ! -e $MARCAS/dono-root ]]; then
        chown -R root:root "$LFS"/{usr,var,etc,lib64,tools} "$LFS/build/obra"
        mkdir -p "$LFS"/{dev,proc,sys,run}
        ln -sfn ../run/systemd/resolve/stub-resolv.conf "$LFS/etc/resolv.conf"
        touch "$MARCAS/dono-root"
    fi
    fazer_fase temporario chroot
}

iso_pronta() { compgen -G "$SAIDA/*.iso" > /dev/null; }
# Se a VM caiu logo depois de gravar, a ISO pode ter ficado incompleta: a soma mostra.
iso_integra() { iso_pronta && (cd "$SAIDA" && sha256sum --status -c -- *.iso.sha256) 2>/dev/null; }

fazer_etapa() {
    titulo "$1: ${DESCRICAO[$1]}"
    ETAPA_ATUAL=$1
    andamento "Etapa $1 | total $((100 * FEITO_TOTAL / PESO_TOTAL))%"
    [[ ! -t 1 || $VERBOSO == sim ]] || printf '\r\e[K'
    case $1 in
        preparo|fontes|cruzado|temporario) "etapa_$1" ;;
        iso|conferencia)
            if [[ -e $FEITAS/$1 ]] && iso_integra; then info "já feita"; return 0; fi
            rm -f "${FEITAS:?}/qemu"
            if [[ $1 == iso ]]; then rodar_na_vm "$RAIZ/iso/montar-iso.sh" "$LOGS/iso.log" || erro "a montagem da ISO falhou; log em $LOGS/iso.log"
            else rodar_na_vm "$RAIZ/iso/conferir-iso.sh" "$LOGS/conferencia.log" || erro "a conferência da ISO encontrou problemas; log em $LOGS/conferencia.log"; fi
            sync -f "$SAIDA" || true
            touch "$FEITAS/$1"
            sync -f "$FEITAS" || true
            somar_feito "$1" "${PESO[$1]}" ;;
        *) fazer_fase "$1" chroot ;;
    esac
}

testar_no_qemu() {   # não invalida a ISO: só avisa
    [[ $TESTAR_NO_QEMU == sim ]] && ! [[ -e $FEITAS/qemu ]] || return 0
    titulo "teste da ISO no QEMU"
    if ! no_virtualbox; then modprobe kvm_intel 2>/dev/null || modprobe kvm_amd 2>/dev/null || true; fi
    if ! no_virtualbox && [[ ! -w /dev/kvm ]]; then
        aviso "sem /dev/kvm, o teste seria muito lento; pulado. Para fazer assim mesmo: ./orquestrador.sh --testar-iso"
        return 0
    fi
    andamento "Testando a ISO no QEMU"
    bash "$RAIZ/iso/testar-iso.sh" < /dev/null > >(while IFS= read -r l; do info "$l"; done) 2>&1 9>&- &
    FILHO=$!
    if wait "$FILHO"; then touch "$FEITAS/qemu"
    else aviso "o teste no QEMU encontrou problemas; veja $SAIDA/teste-qemu.log e as fotos teste-*.png"; fi
    FILHO=''
}

# --- comandos -----------------------------------------------------------------

apagar_arvore() {
    # Nunca apagar com algo montado dentro: um /dev da VM iria junto.
    [[ -z $(findmnt -rno TARGET | grep "^$LFS/") ]] || erro "há algo montado em $LFS; desmonte antes de apagar"
    rm -rf --one-file-system "${TRABALHO:?}/lfs"
}

desmarcar_de() {   # apaga as marcas da etapa pedida e das seguintes
    local alvo=$1 e achou=nao
    case $alvo in
        cruzado|temporario|base)
            info "Recomeçando do zero: apagando $LFS (as fontes baixadas ficam)."
            apagar_arvore ;;
    esac
    for e in "${ETAPAS[@]}"; do
        [[ $e == "$alvo" ]] && achou=sim
        [[ $achou == sim ]] || continue
        rm -f "${FEITAS:?}/${e:?}"
        [[ -z ${FASE[$e]:-} ]] || rm -rf "${MARCAS:?}/${FASE[$e]:?}"
    done
}

limpar() {
    [[ -d $TRABALHO ]] || { info "Nada para limpar."; return; }
    [[ -e $TRABALHO/.area-opc ]] || erro "$TRABALHO não foi criada por este orquestrador; apague você mesmo se for o caso"
    local r
    read -rp "Apagar $TRABALHO (árvore, fontes baixadas e logs)? A pasta saida/ fica. [s/N] " r
    [[ $r == [sS]* ]] || { info "Nada foi apagado."; return; }
    apagar_arvore
    swapoff "$TRABALHO/swap" 2>/dev/null || true
    rm -rf --one-file-system "${TRABALHO:?}"/{fontes,logs,etapas,iso,swap,.trava,orquestrador.pid,.area-opc}
    rmdir "$TRABALHO" 2>/dev/null || info "Sobraram arquivos seus em $TRABALHO; não mexi neles."
    info "Área de trabalho apagada."
}

em_execucao() { [[ -s $PID_ARQ ]] && grep -qa orquestrador.sh "/proc/$(< "$PID_ARQ")/cmdline" 2>/dev/null; }

estado() {
    local e feitas total r
    contar_pesos
    for e in "${ETAPAS[@]}"; do
        if [[ -n ${FASE[$e]:-} ]]; then
            feitas=0 total=0
            while read -r r; do
                total=$((total + 1))
                [[ ! -e $(marca_de "$r") ]] || feitas=$((feitas + 1))
            done < <(receitas_de "$e")
            printf '%-12s %3d%%  %3d de %3d pacotes\n' "$e" "$(pct_etapa "$e")" "$feitas" "$total"
        else
            case $e in
                iso|conferencia) printf '%-12s %3d%%  %s\n' "$e" "$(pct_etapa "$e")" "$([[ -e $FEITAS/$e ]] && echo feita || echo pendente)" ;;
                *) printf '%-12s    -  %s\n' "$e" "refeita a cada execução" ;;
            esac
        fi
    done
    printf '%-12s %3d%%\n' TOTAL $((100 * FEITO_TOTAL / PESO_TOTAL))
    [[ -z $(pulados) ]] || echo "Pulados: $(pulados)"
    if em_execucao; then
        echo "Em execução agora (processo $(< "$PID_ARQ"))."
        [[ ! -s $ANDAMENTO_ARQ ]] || cat "$ANDAMENTO_ARQ"
    fi
}

copiar_logs() {
    mkdir -p "$SAIDA"
    [[ ! -s $LOG_GERAL ]] || cp "$LOG_GERAL" "$SAIDA/compilacao.log"
    [[ ! -s $RESUMO ]] || cp "$RESUMO" "$SAIDA/resumo.tsv"
    [[ ! -s $PAINEL_ARQ ]] || cp "$PAINEL_ARQ" "$SAIDA/painel.log"
    if [[ -n ${SUDO_UID:-} ]]; then chown -R "$SUDO_UID:${SUDO_GID:-$SUDO_UID}" "$SAIDA" 2>/dev/null || true; fi
}

ao_sair() {
    local c=$?
    trap - EXIT INT TERM HUP
    matar_todos
    gravar_marcas || true
    copiar_logs || true
    rm -f "${PID_ARQ:?}" "${ANDAMENTO_ARQ:?}"
    exit "$c"
}

iniciar_em_fundo() {   # iniciar_em_fundo [opções]: só diz que começou depois de conferir
    local pid i
    if em_execucao; then erro "já existe uma execução em andamento (veja: bash orquestrador.sh --acompanhar)"; fi
    mkdir -p "$TRABALHO" "$LOGS"
    chmod 755 "$TRABALHO" "$LOGS"
    touch "$TRABALHO/.area-opc"
    # Sem isto, o fim do sudo poderia derrubar o processo antes do setsid.
    trap '' HUP
    setsid nohup bash "$RAIZ/orquestrador.sh" "$@" < /dev/null > "$FUNDO_ARQ" 2>&1 &
    pid=$!
    for ((i = 0; i < 40; i++)); do
        kill -0 "$pid" 2>/dev/null || break
        # Mais 5 segundos depois de começar, para pegar as falhas do início.
        if em_execucao && ((i >= 10)); then
            info "${C_OK}A compilação começou${C_0} (processo $pid). Acompanhe com: bash orquestrador.sh --acompanhar"
            return 0
        fi
        sleep 0.5
    done
    if kill -0 "$pid" 2>/dev/null; then
        aviso "o processo $pid está vivo, mas ainda não deu sinal; confira com: bash orquestrador.sh --acompanhar"
        return 0
    fi
    if wait "$pid"; then info "Terminou logo: não havia mais nada para fazer."; tail -n 5 "$FUNDO_ARQ"; return 0; fi
    echo "--- saída da compilação ---"
    tail -n 30 "$FUNDO_ARQ"
    echo "---------------------------"
    erro "a compilação parou logo no início (motivo acima)"
}

# Mostra as linhas novas do painel e, embaixo, a linha viva com as porcentagens.
seguir_painel() {   # seguir_painel PID
    local linhas lidas viva=nao atual='' fim=nao
    if [[ ! -t 1 ]]; then tail -n 30 -F --pid="$1" "$PAINEL_ARQ" || true; return 0; fi
    trap 'echo; exit 0' INT
    mapfile -t linhas < "$PAINEL_ARQ"
    lidas=${#linhas[@]}
    tail -n 25 <<< "$(printf '%s\n' "${linhas[@]}")"
    while [[ $fim == nao ]]; do
        # /proc e não "kill -0": o processo é do root e quem olha pode não ser.
        [[ -d /proc/$1 ]] || fim=sim
        mapfile -t linhas < <(tail -n +$((lidas + 1)) "$PAINEL_ARQ" 2>/dev/null)
        if ((${#linhas[@]})); then
            [[ $viva == nao ]] || printf '\r\e[K'
            printf '%s\n' "${linhas[@]}"
            lidas=$((lidas + ${#linhas[@]}))
        fi
        # O arquivo pode ser lido no instante em que é regravado: vazio não conta.
        atual=$(cat "$ANDAMENTO_ARQ" 2>/dev/null) || true
        if [[ -n $atual && $fim == nao ]]; then na_mesma_linha "$atual"; viva=sim; fi
        sleep 1
    done
    [[ $viva == nao ]] || printf '\r\e[K'
}

acompanhar() {
    local i
    if ! em_execucao; then
        if [[ -s $FUNDO_ARQ || -s $PAINEL_ARQ ]]; then
            echo "Últimas linhas da execução anterior:"
            if [[ -s $PAINEL_ARQ ]]; then tail -n 15 "$PAINEL_ARQ"; fi
            if [[ -s $FUNDO_ARQ ]]; then echo "---"; tail -n 15 "$FUNDO_ARQ"; fi
            echo
            aviso "a compilação NÃO está rodando agora."
            echo "Para continuar de onde parou:  bash orquestrador.sh --fundo"
        else
            aviso "a compilação ainda não foi iniciada nesta VM."
            echo "Para começar:  bash orquestrador.sh --fundo"
        fi
        exit 1
    fi
    for ((i = 0; i < 20; i++)); do [[ -e $PAINEL_ARQ ]] && break; sleep 0.5; done
    echo "Acompanhando (Ctrl+C sai da tela; a compilação continua)."
    seguir_painel "$(< "$PID_ARQ")"
    echo
    echo "A execução terminou. Veja o resultado acima ou com: bash orquestrador.sh --estado"
}

compilar() {
    NUCLEOS_TOTAL=$NUCLEOS_MAX
    [[ $NUCLEOS_TOTAL != auto ]] || NUCLEOS_TOTAL=$(nproc)
    JUNTOS=${PACOTES_JUNTOS:-auto}
    if [[ $JUNTOS == auto ]]; then      # 4 threads e 2,5 GB para cada um, no máximo 6
        JUNTOS=$(awk -v t="$NUCLEOS_TOTAL" '/^MemTotal/ {j=int($2/2560000); if (t/4 < j) j=int(t/4); if (j > 6) j=6; if (j < 1) j=1; print j}' /proc/meminfo)
    fi
    [[ $VERBOSO == nao ]] || JUNTOS=1     # na tela, só dá para ler um pacote por vez

    mkdir -p "$TRABALHO" "$LOGS" "$FEITAS" "$SAIDA"
    chmod 755 "$TRABALHO"
    touch "$TRABALHO/.area-opc"
    exec 9>> "$TRABALHO/.trava"
    flock -n 9 || erro "já existe uma execução em andamento (veja: ./orquestrador.sh --acompanhar)"
    echo $$ > "$PID_ARQ"
    PAINEL=$PAINEL_ARQ
    trap ao_sair EXIT
    trap 'printf "\n"; aviso "interrompido; rode ./orquestrador.sh para continuar"; exit 130' INT TERM HUP

    [[ -z $DE ]] || desmarcar_de "$DE"
    if [[ -n $REFAZER ]]; then
        rm -f "$(marca_de "${REFAZER:?}")"
        rm -rf "${MARCAS:?}/80-sistema"        # a limpeza final precisa passar de novo
    fi
    if [[ -n $PULAR ]]; then
        [[ -d $MARCAS ]] || erro "a compilação ainda não começou; não há o que pular"
        mkdir -p "$(dirname "$(marca_de "$PULAR")")"
        echo "pulada $(agora)" > "$(marca_de "$PULAR")"
    fi

    POSICAO=0
    TOTAL=$(todas_receitas | wc -l)
    # Vale a cópia dentro da árvore: a pasta do projeto pode ser compartilhada
    # com o Windows, sem permissões do Linux.
    mkdir -p "$LFS/build"
    sincronizar_scripts
    : > "$LFS/build/trava-instalacao"
    chmod 644 "$LFS/build/trava-instalacao"
    contar_pesos
    # Um engano nos scripts aparece agora, e não depois de horas.
    if [[ -e $RAIZ/validar.sh ]] && ! bash "$RAIZ/validar.sh" > "$LOGS/validar.log" 2>&1; then
        grep -A 5 FALHA "$LOGS/validar.log" || cat "$LOGS/validar.log"
        erro "os scripts têm problemas (acima); a cópia pode estar incompleta. Copie a pasta de novo"
    fi

    local e
    for e in "${ETAPAS[@]}"; do fazer_etapa "$e"; done
    testar_no_qemu

    swapoff "$TRABALHO/swap" 2>/dev/null || true
    rm -f "${TRABALHO:?}/swap"
    titulo "Pronto em $(duracao $((SECONDS - INICIO)))"
    [[ -z $(pulados) ]] || aviso "pacotes pulados: $(pulados)"
    info "ISO:  $(ls "$SAIDA"/*.iso)"
    info "Log:  $SAIDA/compilacao.log"
}

# --- início -------------------------------------------------------------------

ARGS=("$@")
ACAO=compilar
DE='' REFAZER='' PULAR='' MODO_TESTE=completo
while (($#)); do
    case $1 in
        --ajuda|-h|--help) ajuda; exit 0 ;;
        --lista) for e in "${ETAPAS[@]}"; do printf '%-12s %s\n' "$e" "${DESCRICAO[$e]}"; done; exit 0 ;;
        --receitas) todas_receitas; exit 0 ;;
        --validar) shift; exec bash "$RAIZ/validar.sh" "$@" ;;
        --de) DE=${2:?informe a etapa}; shift ;;
        --refazer) REFAZER=$(achar_receita "${2:?informe o pacote}"); shift ;;
        --pular) PULAR=$(achar_receita "${2:?informe o pacote}"); shift ;;
        --verboso) VERBOSO=sim ;;
        --testar-iso) ACAO=testar-iso; if [[ ${2:-} == rapido ]]; then MODO_TESTE=rapido; shift; fi ;;
        --fundo|--acompanhar|--parar|--estado|--entrar|--limpar) ACAO=${1#--} ;;
        *) ajuda; erro "opção desconhecida: $1" ;;
    esac
    shift
done
[[ -z $DE || " ${ETAPAS[*]} " == *" $DE "* ]] || erro "etapa desconhecida: $DE (veja --lista)"
[[ $REFAZER != 10-* && $REFAZER != 20-* ]] || erro "as ferramentas temporárias não podem ser refeitas isoladamente; use --de cruzado"
[[ $ACAO == acompanhar ]] || virar_root "${ARGS[@]}"

case $ACAO in
    compilar) compilar ;;
    fundo)
        resto=()
        for a in "${ARGS[@]}"; do [[ $a == --fundo ]] || resto+=("$a"); done
        iniciar_em_fundo "${resto[@]}" ;;
    acompanhar) acompanhar ;;
    parar)
        em_execucao || erro "não há execução em andamento"
        kill -TERM "$(< "$PID_ARQ")"
        info "Pedido de parada enviado. Para continuar depois: ./orquestrador.sh" ;;
    estado) estado ;;
    limpar) if em_execucao; then erro "há uma execução em andamento; use --parar antes"; fi; limpar ;;
    testar-iso) exec bash "$RAIZ/iso/testar-iso.sh" "$MODO_TESTE" ;;
    entrar)
        [[ -x $LFS/usr/bin/bash && -e $MARCAS/dono-root ]] || erro "o sistema em construção ainda não chegou à etapa temporario"
        NUCLEOS=$(nproc) exec unshare --mount --pid --fork --kill-child --mount-proc \
            bash "$LFS/build/scripts/lib/entrar.sh" shell ;;
esac
