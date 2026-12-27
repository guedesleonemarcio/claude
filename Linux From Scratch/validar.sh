#!/bin/bash
# Verifica os scripts sem compilar nada. Com --urls, testa também os endereços.
set -uo pipefail
RAIZ=$(dirname "$(readlink -f "$0")")
cd "$RAIZ" || exit 1
source lib/comum.sh
ruins=0
ruim() { echo "  [FALHA] $*"; ruins=$((ruins + 1)); }

echo "Sintaxe"
scripts=$({ find . -path ./saida -prune -o -name '*.sh' -print
            ls sistema/bin/* sistema/x11/sessao-xfce sistema/initramfs/init sistema/etc/{profile,bashrc}; })
erros=$(xargs -d '\n' -P 8 -n 1 bash -n <<< "$scripts" 2>&1) || true
[[ -z $erros ]] || ruim "$erros"
echo "  $(wc -l <<< "$scripts") arquivos"

echo "Receitas"
saida=$(awk '
    function ruim(m) { print "RUIM " m }
    { sub(/\r$/, "") }
    FILENAME == "fontes.txt" {
        if (/^#/ || !NF) next
        if (NF != 4 || $1 !~ /^[0-9a-f]+$/ || (length($1) != 32 && length($1) != 64)) ruim("linha inválida em fontes.txt: " $2)
        if ($2 in hash) ruim($2 " repetido em fontes.txt")
        if ($3 !~ /^https?:\/\// || $4 !~ /^(-|https?:\/\/.+)$/) ruim("endereço inválido para " $2)
        hash[$2] = 1; nf++; next
    }
    FNR == 1 {
        fechar(); arq = FILENAME; nr++
        if (arq !~ /^receitas\/[0-9][0-9]-[a-z]+\/[0-9][0-9][0-9][0-9]-.+\.sh$/) ruim("nome fora do padrão: " arq)
        chave = substr(arq, 1, index(arq, "/0") + index(arq, "/1") + 4)
        if (chave in numero) ruim("número repetido: " arq " e " numero[chave])
        numero[chave] = arq
    }
    /^construir\(\)/ { tem_construir = 1 }
    /^FONTES=\(/ {
        tem_fontes = 1
        l = $0; sub(/^FONTES=\(/, "", l); sub(/\).*/, "", l)
        k = split(l, v, " ")
        for (i = 1; i <= k; i++) {
            decl[v[i]] = 1; usada[v[i]] = 1
            if (!(v[i] in hash)) ruim(arq " usa " v[i] ", que não está em fontes.txt")
        }
    }
    {
        l = $0
        while (match(l, /\.\.\/[A-Za-z0-9_+.-]+\.(patch|tar\.[a-z0-9]+|tgz|lock)/)) {
            pedido[substr(l, RSTART + 3, RLENGTH - 3)] = 1
            l = substr(l, RSTART + RLENGTH)
        }
    }
    function fechar(  f) {
        if (arq == "") return
        if (!tem_construir) ruim(arq " não define construir()")
        if (!tem_fontes) ruim(arq " não define FONTES")
        for (f in pedido) if (!(f in decl)) ruim(arq " usa ../" f " sem declarar em FONTES")
        split("", decl); split("", pedido); tem_construir = tem_fontes = 0
    }
    END {
        fechar()
        for (f in hash) if (!(f in usada)) ruim(f " está em fontes.txt e ninguém usa")
        print nr " receitas, " nf " fontes"
    }' fontes.txt receitas/*/*.sh)
while IFS= read -r l; do
    if [[ $l == RUIM* ]]; then ruim "${l#RUIM }"; else echo "  $l"; fi
done <<< "$saida"

sobra=$(comm -13 <(cd receitas && printf '%s\n' */*.sh | sort) <(tr -d '\r' < pesos.txt | awk '!/^#/ {print $1}' | sort))
[[ -s pesos.txt && -z $sobra ]] || ruim "pesos.txt ausente ou com receita que não existe: $sobra"

# Cada dependência precisa existir e vir antes, na mesma etapa.
ruins_dep=$(awk '
    FNR == NR { existe[$1] = 1; next }
    { sub(/\r$/, "") } /^#/ || !NF { next }
    { r = $1; sub(/:$/, "", r); e = r; sub(/\/.*/, "", e); lida[r] = 1
      if (!(r in existe)) print r " não existe"
      for (i = 2; i <= NF; i++) { d = e "/" $i; if (!(d in existe)) print r " espera " d ", que não existe"; else if (d >= r) print r " espera " d ", que vem depois" } }
    ' <(cd receitas && printf '%s\n' */*.sh | sed 's/\.sh$//') dependencias.txt)
[[ -s dependencias.txt && -z $ruins_dep ]] || ruim "dependencias.txt: $ruins_dep"

echo "Arquivos do sistema"
for f in $(grep -rhoE '\bcolocar [0-7]{3} +[^ ]+' receitas/80-sistema | awk '{print $3}' | tr -d '"' | grep -v '\$'); do
    [[ -s sistema/$f ]] || ruim "falta sistema/$f"
done
for f in grafico texto verificar-rx580 instalar; do [[ -s sistema/bin/$f ]] || ruim "falta sistema/bin/$f"; done
if command -v grub-script-check > /dev/null; then grub-script-check iso/grub.cfg || ruim "iso/grub.cfg"; fi
if command -v shellcheck > /dev/null; then
    shellcheck -S error -e SC1090,SC1091 orquestrador.sh validar.sh lib/*.sh iso/*.sh sistema/bin/* || ruim "shellcheck"
else echo "  (shellcheck não instalado: verificação extra pulada)"; fi

if [[ ${1:-} == --urls ]]; then
    echo "Endereços"
    testar_url() {
        local c
        c=$(curl -sIL -o /dev/null -m 25 --retry 1 -w '%{http_code}' "$2")
        [[ $c == 200 ]] || c=$(curl -sL -r 0-99 -o /dev/null -m 25 --retry 1 -w '%{http_code}' "$2")
        [[ $c == 200 || $c == 206 ]] || echo "$c $1 $2"
    }
    export -f testar_url
    mortos=$(tr -d '\r' < fontes.txt | grep -vE '^(#|$)' | awk '{print $2, $3}' | xargs -P 20 -L 1 bash -c 'testar_url "$@"' _)
    [[ -z $mortos ]] || { echo "$mortos"; ruim "$(wc -l <<< "$mortos") endereço(s) sem resposta (o espelho ainda pode atender)"; }
fi

echo
if ((ruins)); then echo "$ruins problema(s)."; exit 1; fi
echo "Tudo certo."
