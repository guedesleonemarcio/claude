# libva-2.24.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libva.html
FONTES=(libva-2.24.1.tar.gz)

construir() {
mkdir -p build
cd build

meson setup --prefix=$XORG_PREFIX --buildtype=release ..
ninja

ninja install
}
