# Libdrm-2.4.134
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libdrm.html
FONTES=(libdrm-2.4.134.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=$XORG_PREFIX \
            --buildtype=release   \
            -D udev=true          \
            -D valgrind=disabled  \
            ..
ninja

ninja install
}
