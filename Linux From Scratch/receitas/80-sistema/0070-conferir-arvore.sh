# Confere se o sistema está completo antes de virar ISO
FONTES=()

construir() {
{ set +x; } 2>/dev/null
local ruins=0 a p lib
problema() { echo "FALTA: $*"; ruins=$((ruins + 1)); }

for p in bash man systemctl sudo login agetty nmtui NetworkManager wpa_supplicant iw gpm whiptail \
    grub-install efibootmgr sfdisk mkfs.ext4 mkfs.fat Xorg startx xauth startxfce4 xfce4-session xfwm4 \
    xfce4-panel xfdesktop xfsettingsd xfce4-terminal thunar glxinfo dbus-update-activation-environment \
    ssh scp sftp ssh-keygen ssh-copy-id sshd firefox bluetoothctl bluetoothd pipewire pipewire-pulse wireplumber wpctl pactl grafico texto instalar atualizar-firefox verificar-rx580; do
    type -P "$p" > /dev/null || problema "comando $p"
done
for a in /boot/vmlinuz-opc /usr/lib/systemd/systemd /usr/lib/grub/i386-pc/modinfo.sh \
    /usr/lib/grub/x86_64-efi/modinfo.sh /usr/lib/firmware/amdgpu/polaris10_mc.bin.zst \
    /usr/lib/firmware/regulatory.db /etc/udev/rules.d/60-wifi-usb.rules /usr/bin/eject \
    /usr/lib/firmware/{ath9k_htc/htc_9271-1.4.0.fw,mediatek/mt7601u.bin,mediatek/mt7610u.bin}.zst \
    /usr/lib/firmware/rtlwifi/{rtl8188eufw,rtl8192eu_nic,rtl8192cufw_TMSC}.bin.zst \
    /usr/lib/firmware/rtw88/{rtw8812a_fw,rtw8821a_fw,rtw8822b_fw}.bin.zst /usr/lib/firmware/rtw89/{rtw8851b_fw,rtw8852a_fw,rtw8852b_fw}.bin.zst \
    /usr/lib/xorg/modules/drivers/modesetting_drv.so /usr/lib/xorg/modules/input/libinput_drv.so \
    /etc/pki/tls/certs/ca-bundle.crt /usr/libexec/opc/sessao-xfce \
    /usr/libexec/sshd-session /usr/libexec/sshd-auth /usr/libexec/sftp-server \
    /opt/firefox/libxul.so /usr/lib/libpulse.so.0 /usr/lib/systemd/user/pipewire-pulse.socket \
    /usr/lib/systemd/system/bluetooth.service /usr/lib/firmware/rtl_bt/rtl8761bu_fw.bin.zst \
    /etc/ssh/sshd_config /etc/pam.d/sshd /usr/lib/systemd/system/sshd.service; do
    [[ -s $a ]] || problema "$a"
done
compgen -G '/usr/lib/dri/radeonsi_dri.so' > /dev/null || compgen -G '/usr/lib/libgallium*.so' > /dev/null || problema "driver OpenGL radeonsi"

id sshd > /dev/null 2>&1 || problema "usuário sshd"
if compgen -G '/etc/ssh/ssh_host_*' > /dev/null; then problema "chaves SSH na imagem: seriam iguais em toda instalação"; fi

local kernel
kernel=$(basename /usr/lib/modules/*-opc)
for p in amdgpu iwlmvm ath9k rtl8xxxu mt7921e rt2800usb brcmfmac r8169 e1000e snd_hda_intel btusb hidp \
    ath9k_htc mt7601u mt76x0u mt76x2u mt7921u rtl8192cu rtw88_8812au rtw88_8814au rtw88_8821au rtw88_8821cu rtw88_8822bu \
    rtw89_8851bu rtw89_8852au rtw89_8852bu rtw89_8852cu r8152 \
    e1000 pcnet32 virtio_net vmwgfx vboxvideo snd_intel8x0; do
    modinfo -k "$kernel" "$p" > /dev/null 2>&1 || problema "módulo $p do kernel $kernel"
done

compgen -G '/usr/share/vulkan/icd.d/radeon_icd*.json' > /dev/null || aviso "driver Vulkan da AMD não encontrado"

echo "Procurando bibliotecas ausentes..."
while IFS= read -r a; do
    # O ldd devolve erro para scripts e programas estáticos: não é problema.
    lib=$(ldd "$a" 2>/dev/null | awk '/not found/ {print $1}' | sort -u | tr '\n' ' ') || true
    [[ -n $lib ]] || continue
    case ${a##*/} in
        Xorg|xfce4-*|xfwm4|xfdesktop|xfsettingsd|thunar|Thunar|NetworkManager|nmtui|wpa_supplicant|sudo|glxinfo|ssh|sshd|sshd-session|sshd-auth|pipewire|wireplumber|bluetoothd|bluetoothctl)
            problema "$a precisa de $lib" ;;
        *) aviso "$a precisa de $lib" ;;
    esac
done < <(find /usr/bin /usr/sbin /usr/libexec /usr/lib/xorg /usr/lib/xfce4 /usr/lib/dri -type f -perm /111 2>/dev/null)

lib=$(LD_LIBRARY_PATH=/opt/firefox ldd /opt/firefox/libxul.so 2>/dev/null | awk '/not found/ {print $1}' | sort -u | tr '\n' ' ') || true
[[ -z $lib ]] || problema "Firefox precisa de $lib"
type -P blueman-manager > /dev/null || aviso "sem a janela de Bluetooth (blueman); use bluetoothctl"

[[ $(readlink /etc/systemd/system/default.target) == *multi-user.target ]] || problema "modo texto como padrão"
((ruins == 0)) || erro "$ruins item(ns) faltando no sistema"
echo "Sistema completo."
}
