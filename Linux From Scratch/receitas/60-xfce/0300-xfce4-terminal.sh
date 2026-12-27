# xfce4-terminal-1.2.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-terminal.html
FONTES=(xfce4-terminal-1.2.0.tar.xz)

construir() {
sed -e '570i #ifdef HAVE_GTK_LAYER_SHELL' \
    -e '574a #endif'                      \
    -i  terminal/terminal-window-dropdown.c

mkdir -p build
cd    build

meson setup ..      \
      --prefix=/usr \
      --buildtype=release \
      -D doc=false
ninja

ninja install
}
