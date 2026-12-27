#!/bin/bash
# Executa UMA receita, num processo só dela. Quem chama é lib/entrar.sh.
# uso: executar-receita.sh PASTA_BUILD FASE/NOME.sh
#
# Nada aqui pode rodar dentro de "if" ou "||": isso desligaria o "set -e" e um
# "make" quebrado passaria despercebido.
set -Eeo pipefail
set +h
umask 022

BUILD=$1
RECEITA=$2
NOME=$(basename "$RECEITA" .sh)
OBRA=$BUILD/obra/$NOME
SISTEMA=$BUILD/scripts/sistema

erro()  { { set +x; } 2>/dev/null; echo "ERRO-RECEITA: $*" >&2; exit 1; }
aviso() { echo "AVISO-RECEITA: $*" >&2; }


# colocar MODO ORIGEM DESTINO: instala sistema/ORIGEM trocando @NOME@ pelo valor em config.sh
colocar() {
    local v conteudo
    conteudo=$(< "$SISTEMA/$2")
    for v in NOME_DISTRO ID_DISTRO VERSAO_DISTRO ROTULO_ISO USUARIO MAQUINA IDIOMA \
             TECLADO_CONSOLE FONTE_CONSOLE TECLADO_X_LAYOUT TECLADO_X_MODELO; do
        conteudo=${conteudo//"@$v@"/"${!v}"}
    done
    install -d "$(dirname "$3")"
    printf '%s\n' "$conteudo" > "$3"
    chmod "$1" "$3"
}

ao_sair() {
    local c=$?
    { set +x; } 2>/dev/null
    ((c == 0)) && return
    echo
    echo "### $NOME terminou com código $c em $PWD"
    local f
    for f in config.log meson-logs/meson-log.txt CMakeFiles/CMakeError.log; do
        [[ -f $f ]] || continue
        echo "### últimos erros de $f"
        grep -nE 'error:|ERROR|undefined reference|No such file' "$f" | tail -n 15
    done
    return 0
}
trap ao_sair EXIT
trap '{ c=$?; set +x; } 2>/dev/null; echo "### falhou: $BASH_COMMAND (código $c)" >&2' ERR

# Com vários pacotes ao mesmo tempo, só um instala por vez: índices como fonts.dir,
# ld.so.cache e o de ícones são um arquivo só para todos.
if [[ -n ${EM_PARALELO:-} ]]; then
    instalando() { local a; for a; do [[ $a != *install* ]] || return 0; done; return 1; }
    em_fila() {   # em_fila PROGRAMA ARGUMENTOS
        local programa
        programa=$(type -P "$1")
        if instalando "${@:2}"; then flock "$BUILD/trava-instalacao" "$programa" "${@:2}"; else "$programa" "${@:2}"; fi
    }
    make()  { em_fila make "$@"; }
    ninja() { em_fila ninja "$@"; }
    meson() { em_fila meson "$@"; }
    cmake() { em_fila cmake "$@"; }
    pip3()  { em_fila pip3 "$@"; }
    sempre_em_fila() { flock "$BUILD/trava-instalacao" "$(type -P "$1")" "${@:2}"; }
    ldconfig()                { sempre_em_fila ldconfig "$@"; }
    glib-compile-schemas()    { sempre_em_fila glib-compile-schemas "$@"; }
    update-desktop-database() { sempre_em_fila update-desktop-database "$@"; }
    update-mime-database()    { sempre_em_fila update-mime-database "$@"; }
fi

nucleos_agora=$NUCLEOS
source "$BUILD/scripts/config.sh"
NUCLEOS=$nucleos_agora
FONTES=()
source "$BUILD/scripts/receitas/$RECEITA"

rm -rf "$OBRA"
mkdir -p "$OBRA"
cd "$OBRA"
for f in "${FONTES[@]}"; do
    [[ -s $BUILD/fontes/$f ]] || erro "fonte ausente: $f"
    ln -s "$BUILD/fontes/$f" "$f"
done
if ((${#FONTES[@]})); then
    tar --no-same-owner -xf "${FONTES[0]}"
    shopt -s nullglob
    pastas=(*/)
    shopt -u nullglob
    if ((${#pastas[@]} == 1)); then cd "${pastas[0]}"; fi
fi

PS4='+ '
set -x
construir
{ set +x; } 2>/dev/null

if [[ $TESTES == sim ]] && declare -F testar >/dev/null; then
    echo "### testes de $NOME"
    trap - ERR
    set +e
    ( testar )
    c=$?
    set -e
    ((c == 0)) || aviso "testes de $NOME terminaram com código $c (veja o log)"
fi

cd /
rm -rf "$OBRA"
echo "### $NOME concluído"
