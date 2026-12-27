# Teclado do Xorg, padrões do XFCE e comandos da distribuição
FONTES=()

construir() {
colocar 644 x11/10-teclado.conf /etc/X11/xorg.conf.d/10-teclado.conf
colocar 644 x11/20-toque.conf   /etc/X11/xorg.conf.d/20-toque.conf
colocar 755 x11/sessao-xfce     /usr/libexec/opc/sessao-xfce

local c
for c in grafico texto verificar-rx580 instalar atualizar-firefox; do colocar 755 "bin/$c" "/usr/bin/$c"; done
colocar 755 bin/instalador-tty /usr/libexec/opc/instalador-tty

# Tema de ícones completo; o Adwaita atual não traz mais todos os que o XFCE usa.
local xs=/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
if [[ -e $xs ]]; then
    sed -i 's|name="IconThemeName" type="[a-z]*"\( value="[^"]*"\)\?|name="IconThemeName" type="string" value="nuoveXT2"|' "$xs"
fi
grep -q nuoveXT2 "$xs" || aviso "tema de ícones padrão não ajustado"

# Controle de volume no painel, ao lado da bandeja (onde fica o Bluetooth).
local painel=/etc/xdg/xfce4/panel/default.xml
if ! grep -q pulseaudio "$painel"; then
    sed -i -e 's|^\( *\)<value type="int" value="6"/>|&\n\1<value type="int" value="19"/>|' \
           -e 's|^\( *\)<property name="plugin-18".*|&\n\1<property name="plugin-19" type="string" value="pulseaudio"/>|' "$painel"
fi
[[ $(grep -cE 'value="19"|"plugin-19"' "$painel") == 2 ]] || aviso "controle de volume fora do painel; adicione pelo menu dele"

glib-compile-schemas /usr/share/glib-2.0/schemas
gtk-update-icon-cache -qtf /usr/share/icons/hicolor
update-desktop-database
update-mime-database /usr/share/mime
fc-cache -s
}
