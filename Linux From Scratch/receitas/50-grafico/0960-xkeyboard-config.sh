# XKeyboardConfig-2.48
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xkeyboard-config.html
FONTES=(xkeyboard-config-2.48.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=$XORG_PREFIX --buildtype=release ..
ninja

ninja install
}
