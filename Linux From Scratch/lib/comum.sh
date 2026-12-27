# shellcheck shell=bash
# Funções usadas pelo orquestrador e pelos scripts da ISO.

if [[ -t 1 ]]; then
    C_OK=$'\e[32m' C_ERRO=$'\e[31m' C_AVISO=$'\e[33m' C_TIT=$'\e[1;36m' C_0=$'\e[0m'
else
    C_OK='' C_ERRO='' C_AVISO='' C_TIT='' C_0=''
fi

agora()   { date '+%Y-%m-%d %H:%M:%S'; }
painel()  { [[ -n ${PAINEL:-} ]] && printf '%s %s\n' "$(agora)" "$*" >> "$PAINEL" || true; return 0; }
titulo()  { printf '\n%s== %s ==%s\n' "$C_TIT" "$*" "$C_0"; painel "== $* =="; }
info()    { printf '%s\n' "$*"; painel "$*"; }
aviso()   { printf '%sAVISO:%s %s\n' "$C_AVISO" "$C_0" "$*" >&2; painel "AVISO: $*"; }
erro()    { printf '%sERRO:%s %s\n' "$C_ERRO" "$C_0" "$*" >&2; painel "ERRO: $*"; exit 1; }

# O KVM dentro do VirtualBox (VT-x aninhado) pode travar a VM inteira com "Guru Meditation".
no_virtualbox() { grep -qis virtualbox "${DMI_PRODUTO:-/sys/class/dmi/id/product_name}"; }

duracao() {
    local s=$1
    if ((s >= 3600)); then printf '%dh%02dm%02ds' $((s/3600)) $((s%3600/60)) $((s%60))
    else printf '%dm%02ds' $((s/60)) $((s%60)); fi
}

# Copia um arquivo de texto sem o CR do Windows (a pasta pode vir de lá).
copiar_texto() { sed 's/\r$//' "$1" > "$2"; }

livre_mb() { df -Pm "$1" | awk 'NR==2 {print $4}'; }

hash_confere() {   # hash_confere HASH ARQUIVO   (md5 ou sha256, pelo tamanho)
    local prog=sha256sum
    ((${#1} == 32)) && prog=md5sum
    [[ -s $2 && $($prog < "$2" | cut -d' ' -f1) == "$1" ]]
}
