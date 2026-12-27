# libdisplay-info-0.4.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libdisplay-info.html
FONTES=(libdisplay-info-0.4.0.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
