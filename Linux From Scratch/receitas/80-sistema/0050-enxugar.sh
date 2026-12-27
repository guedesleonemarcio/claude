# Remove símbolos de depuração e sobras da compilação
FONTES=()

enxugar_um() {
    local f=$1 modo=--strip-unneeded t
    [[ $(head -c 4 "$f" | tail -c 3) == ELF ]] || [[ $f == *.a ]] || return 0
    case $f in *.a|*/ld-linux*|*/libc.so*|*/libthread_db*) modo=--strip-debug ;; esac
    t=$f.enxugando
    # Trabalha numa cópia e troca de uma vez: o arquivo pode estar em uso agora.
    if cp -a "$f" "$t" && strip "$modo" "$t" 2>/dev/null; then mv -f "$t" "$f"; else rm -f "$t"; fi
}

construir() {
rm -rf /root/.cargo /root/.cache /root/.rustup
find /usr/lib /usr/libexec -name '*.la' -delete
find /usr -name '*.enxugando' -delete
if [[ $ENXUGAR == sim ]]; then
    export -f enxugar_um
    find /usr/bin /usr/sbin /usr/lib /usr/libexec \
        \( -path /usr/lib/modules -o -path /usr/lib/firmware -o -path /usr/lib/grub \) -prune -o \
        -type f \( -perm /111 -o -name '*.so*' -o -name '*.a' \) ! -perm /6000 ! -name 'libLLVM*.a' -print0 |
        xargs -0 -r -P "$NUCLEOS" -n 40 bash -c 'for f; do enxugar_um "$f"; done; true' _
fi
ldconfig
bash -c 'true' || erro "o bash deixou de funcionar depois da limpeza"

find /var/log -type f -exec truncate -s 0 {} +
rm -f /var/lib/systemd/random-seed
rm -f /etc/ssh/ssh_host_*          # cada máquina cria as suas chaves
# Vazio (e não ausente): cada máquina gera a sua identidade no primeiro início.
: > /etc/machine-id
}
