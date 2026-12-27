# libpciaccess
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libpciaccess-0.19.tar.xz)

construir() {
meson setup --prefix=$XORG_PREFIX --buildtype=release build
ninja -C build
ninja -C build install
}
