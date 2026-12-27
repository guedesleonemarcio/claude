# libgudev-238
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgudev.html
FONTES=(libgudev-238.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
