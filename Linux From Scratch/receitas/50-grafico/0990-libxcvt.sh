# libxcvt-0.1.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libxcvt.html
FONTES=(libxcvt-0.1.3.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=$XORG_PREFIX --buildtype=release ..
ninja

ninja install
}
