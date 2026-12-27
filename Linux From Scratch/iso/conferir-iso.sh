#!/bin/bash
# Confere a ISO por dentro, sem iniciar.
set -uo pipefail
RAIZ=$(dirname "$(dirname "$(readlink -f "$0")")")
source "$RAIZ/lib/comum.sh"
source <(sed 's/\r$//' "$RAIZ/config.sh")
ISO=$RAIZ/saida/$ID_DISTRO-$VERSAO_DISTRO-amd64.iso
SQUASH=$TRABALHO/iso/raiz/live/sistema.squashfs
T=$(mktemp -d)
trap 'rm -rf "${T:?}"' EXIT
ruins=0
teste() {   # teste DESCRICAO COMANDO...
    local d=$1; shift
    if "$@" > /dev/null 2>&1; then echo "  [ ok ] $d"; else echo "  [FALHA] $d"; ruins=$((ruins + 1)); fi
}

[[ -s $ISO ]] || erro "ISO não encontrada: $ISO"
(cd "$(dirname "$ISO")" && teste "soma sha256 da ISO" sha256sum -c "$(basename "$ISO").sha256")
xorriso -indev "$ISO" -report_el_torito plain -pvd_info > "$T/boot" 2>&1
xorriso -indev "$ISO" -find / -type f > "$T/arquivos" 2>/dev/null
teste "rótulo $ROTULO_ISO"         grep -qE "Volume [Ii]d *: *'?$ROTULO_ISO" "$T/boot"
teste "inicia em BIOS"             grep -qE 'El Torito boot img.*BIOS' "$T/boot"
teste "inicia em UEFI"             grep -qE 'El Torito boot img.*UEFI' "$T/boot"
teste "gravável em pendrive (MBR)" bash -c '[[ $(tail -c +511 "$1" | head -c 2 | od -An -tx1 | tr -d " ") == 55aa ]]' _ "$ISO"
for f in /boot/vmlinuz-opc /boot/initramfs-opc.img /boot/grub/grub.cfg /live/sistema.squashfs; do
    teste "contém $f" grep -qF "'$f'" "$T/arquivos"
done
teste "menu com opções de instalação" grep -q 'opc.instalar=disco' "$TRABALHO/iso/raiz/boot/grub/grub.cfg"
xorriso -osirrox on -indev "$ISO" -extract /live/sistema.squashfs.sha256 "$T/soma" > /dev/null 2>&1
teste "sistema compactado íntegro" bash -c '[[ $(cut -d" " -f1 "$1") == $(sha256sum < "$2" | cut -d" " -f1) ]]' _ "$T/soma" "$SQUASH"

unsquashfs -ll -d '' "$SQUASH" > "$T/sistema" 2>/dev/null
for f in /usr/bin/grafico /usr/bin/texto /usr/bin/instalar /usr/bin/verificar-rx580 /usr/bin/nmtui /usr/bin/firefox /opt/firefox/libxul.so \
    /usr/bin/pipewire /usr/bin/wireplumber /usr/bin/bluetoothctl \
    /usr/bin/startxfce4 /usr/bin/Xorg /usr/sbin/sshd /usr/lib/systemd/system/sshd.service /usr/lib/firmware/amdgpu/polaris10_mc.bin.zst \
    /usr/lib/firmware/regulatory.db /boot/vmlinuz-opc; do
    teste "sistema contém $f" grep -qE " $f( |\$)" "$T/sistema"
done
teste "sistema contém o módulo amdgpu"  grep -q '/amdgpu.ko' "$T/sistema"
teste "sistema contém Wi-Fi Intel"      grep -q '/iwlwifi.ko' "$T/sistema"
teste "sistema contém Bluetooth USB"    grep -q '/btusb.ko' "$T/sistema"
teste "sistema contém vídeo do VirtualBox" grep -q '/vmwgfx.ko' "$T/sistema"
teste "inicia em modo texto"            grep -qE '/etc/systemd/system/default.target -> .*multi-user.target' "$T/sistema"
teste "sem chaves SSH prontas"          bash -c '! grep -q "/etc/ssh/ssh_host_" "$1"' _ "$T/sistema"
teste "sem sobras da compilação"        bash -c '! grep -qE " /(build|opt/rustc)" "$1"' _ "$T/sistema"

if ((ruins)); then erro "$ruins problema(s) na ISO"; fi
info "ISO conferida. Para testar no QEMU: ./orquestrador.sh --testar-iso"
