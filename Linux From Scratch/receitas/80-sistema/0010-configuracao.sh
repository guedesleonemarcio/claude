# Arquivos de configuração da distribuição
FONTES=()

construir() {
echo "$MAQUINA" > /etc/hostname
colocar 644 etc/hosts      /etc/hosts
colocar 644 etc/os-release /usr/lib/os-release
ln -sfn ../usr/lib/os-release /etc/os-release
colocar 644 etc/issue      /etc/issue
colocar 644 etc/profile    /etc/profile
colocar 644 etc/bashrc     /etc/bashrc
colocar 644 etc/inputrc    /etc/inputrc
mkdir -p /etc/profile.d /etc/skel

echo "LANG=$IDIOMA" > /etc/locale.conf
printf 'KEYMAP=%s\nFONT=%s\n' "$TECLADO_CONSOLE" "$FONTE_CONSOLE" > /etc/vconsole.conf
printf '/bin/sh\n/bin/bash\n/usr/bin/bash\n' > /etc/shells
echo '# preenchido pelo instalador' > /etc/fstab
echo 'source /etc/bashrc' > /etc/skel/.bashrc
echo '[[ -r ~/.bashrc ]] && source ~/.bashrc' > /etc/skel/.bash_profile

[[ -n $(find /usr/share/keymaps -name "$TECLADO_CONSOLE.map*" -print -quit) ]] || erro "mapa de teclado inexistente: $TECLADO_CONSOLE"
[[ -n $(find /usr/share/consolefonts -name "$FONTE_CONSOLE.psf*" -print -quit) ]] || erro "fonte de console inexistente: $FONTE_CONSOLE"
[[ -e /usr/share/zoneinfo/$FUSO ]] || erro "fuso desconhecido: $FUSO"
ln -sfn "/usr/share/zoneinfo/$FUSO" /etc/localtime
if ! locale -a | grep -ix "${IDIOMA%.*}.utf-*8" > /dev/null; then localedef -i "${IDIOMA%.*}" -f UTF-8 "$IDIOMA"; fi

# Mensagens do kernel não atropelam o login; erros continuam aparecendo.
echo 'kernel.printk = 4 4 1 7' > /etc/sysctl.d/10-console.conf

ln -sfn ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
}
