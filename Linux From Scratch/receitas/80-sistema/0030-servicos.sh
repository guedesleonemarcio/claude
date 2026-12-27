# Serviços e modo de inicialização
FONTES=()

construir() {
colocar 644 etc/nm-polkit.conf /etc/NetworkManager/NetworkManager.conf
colocar 644 etc/60-wifi-usb.rules /etc/udev/rules.d/60-wifi-usb.rules
udevadm verify --no-style /etc/udev/rules.d/60-wifi-usb.rules || aviso "confira a regra 60-wifi-usb.rules"

# A distribuição inicia em modo texto; o XFCE só abre com o comando "grafico".
systemctl set-default multi-user.target

local s
for s in NetworkManager.service wpa_supplicant.service gpm.service systemd-resolved.service \
         systemd-timesyncd.service getty@tty1.service bluetooth.service; do
    systemctl enable "$s"
done
# Som: um PipeWire por usuário, iniciado quando algum programa precisa dele.
systemctl enable --global pipewire.socket pipewire-pulse.socket wireplumber.service
# O NetworkManager cuida da rede: o networkd junto disputaria as interfaces, e os
# "wait-online" só atrasariam o início quando não há cabo nem Wi-Fi.
for s in $(cd /usr/lib/systemd/system && ls -d systemd-networkd*.{service,socket} 2>/dev/null) \
         NetworkManager-wait-online.service systemd-oomd.service systemd-oomd.socket; do
    systemctl disable "$s" || true
done

# Servidor SSH: o instalador ativa no computador; na ISO depende de SSH_NA_ISO.
colocar 644 etc/sshd_config  /etc/ssh/sshd_config
colocar 644 etc/sshd.service /usr/lib/systemd/system/sshd.service
mkdir -p /etc/ssh/sshd_config.d
rm -f /tmp/chave-teste /tmp/chave-teste.pub
ssh-keygen -q -t ed25519 -N '' -f /tmp/chave-teste
/usr/sbin/sshd -t -h /tmp/chave-teste
rm -f /tmp/chave-teste /tmp/chave-teste.pub
if [[ ${SSH_NA_ISO:-sim} == sim ]]; then systemctl enable sshd.service; else systemctl disable sshd.service; fi

systemctl mask systemd-networkd-wait-online.service NetworkManager-wait-online.service
[[ $(systemctl get-default) == multi-user.target ]] || erro "o modo texto não ficou como padrão"
}
