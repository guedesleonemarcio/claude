# Initramfs da ISO, feito com os próprios programas da distribuição
# O orquestrador empacota /build/initramfs na etapa "iso".
FONTES=()

construir() {
local r=/build/initramfs p lib
rm -rf /build/initramfs
mkdir -p $r/usr/{bin,lib,sbin} $r/{dev,proc,sys,run,raiz,lib64}
ln -s usr/bin $r/bin
ln -s usr/lib $r/lib
ln -s usr/sbin $r/sbin
mknod -m 600 $r/dev/console c 5 1

for p in bash mount umount blkid switch_root mkdir sleep cp cat ls stat dmesg; do
    install -Dm755 "$(readlink -f "$(type -P $p)")" "$r/usr/bin/$p"
    # Também a ld-linux, que o kernel procura em /lib64.
    for lib in $(ldd "$(type -P $p)" | grep -o '/[^ ]*'); do
        [[ -e $r$lib ]] || install -Dm755 "$(readlink -f "$lib")" "$r$lib"
    done
done
ln -sf bash $r/usr/bin/sh
colocar 755 initramfs/init $r/init

chroot $r /usr/bin/bash -c 'for p in mount umount blkid switch_root cp stat; do versao=$("$p" --version) || exit 1; done' ||
    erro "algum programa do initramfs não funciona isolado"
}
