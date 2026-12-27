# xfce4-pulseaudio-plugin-0.5.1 (controle de volume no painel)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-pulseaudio-plugin.html
FONTES=(xfce4-pulseaudio-plugin-0.5.1.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D mixer-command="xfce4-terminal --title=Volume -x alsamixer"
ninja

ninja install
}
