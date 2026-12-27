#!/bin/bash
# Transforma a árvore pronta em uma ISO que inicia em BIOS e UEFI, de DVD ou pendrive.
# Chamado pelo orquestrador (etapa "iso").
set -euo pipefail
RAIZ=$(dirname "$(dirname "$(readlink -f "$0")")")
source "$RAIZ/lib/comum.sh"
source <(sed 's/\r$//' "$RAIZ/config.sh")
LFS=$TRABALHO/lfs
AREA=$TRABALHO/iso
DENTRO=$AREA/raiz
SAIDA=$RAIZ/saida
NOME_ISO=$ID_DISTRO-$VERSAO_DISTRO-amd64.iso

[[ -s $LFS/boot/vmlinuz-opc ]] || erro "kernel não encontrado na árvore"
[[ -x $LFS/build/initramfs/init ]] || erro "initramfs não encontrado na árvore"
[[ $ROTULO_ISO =~ ^[A-Z0-9_]{1,16}$ ]] || erro "ROTULO_ISO inválido em config.sh: $ROTULO_ISO"
(($(livre_mb "$TRABALHO") > 9000)) || erro "são precisos 9 GB livres em $TRABALHO para montar a ISO"

rm -rf "${AREA:?}/raiz"
mkdir -p "$DENTRO/boot/grub" "$DENTRO/live" "$SAIDA"

# O GRUB da distribuição é compilado sem o conversor de fontes; usa a do Debian.
install -Dm644 /usr/share/grub/unicode.pf2 "$LFS/usr/share/grub/unicode.pf2"

info "Empacotando o initramfs..."
(cd "$LFS/build/initramfs" && find . -print0 | cpio --null -o -H newc --owner=0:0 --quiet) |
    zstd -q -T0 -15 > "$DENTRO/boot/initramfs-opc.img"
cp "$LFS/boot/vmlinuz-opc" "$DENTRO/boot/"

info "Compactando o sistema (alguns minutos)..."
mksquashfs "$LFS" "$DENTRO/live/sistema.squashfs" -noappend -no-progress -xattrs \
    -comp zstd -Xcompression-level "$SQUASH_NIVEL" -b 256K -wildcards \
    -e 'build' 'opt/rustc*' 'dev/*' 'proc/*' 'sys/*' 'run/*' 'tmp/*' 'var/tmp/*' 'lost+found' \
       'usr/lib/libLLVM*.a' 'usr/include/glib-2.0.old' 'usr/share/gtk-doc'
(cd "$DENTRO/live" && sha256sum sistema.squashfs > sistema.squashfs.sha256)

info "Montando a ISO..."
grub_cfg=$(tr -d '\r' < "$RAIZ/iso/grub.cfg")
for v in NOME_DISTRO VERSAO_DISTRO ROTULO_ISO; do grub_cfg=${grub_cfg//"@$v@"/"${!v}"}; done
printf '%s\n' "$grub_cfg" > "$DENTRO/boot/grub/grub.cfg"
grub-script-check "$DENTRO/boot/grub/grub.cfg"

rm -f "${AREA:?}/nova.iso"
grub-mkrescue -o "$AREA/nova.iso" "$DENTRO" -- -volid "$ROTULO_ISO"
rm -f "${SAIDA:?}/$NOME_ISO" "${SAIDA:?}/$NOME_ISO.sha256"
cp "$AREA/nova.iso" "$SAIDA/$NOME_ISO"
rm -f "${AREA:?}/nova.iso"
(cd "$SAIDA" && sha256sum "$NOME_ISO" > "$NOME_ISO.sha256")
info "ISO pronta: $SAIDA/$NOME_ISO ($(du -m "$SAIDA/$NOME_ISO" | cut -f1) MB)"
