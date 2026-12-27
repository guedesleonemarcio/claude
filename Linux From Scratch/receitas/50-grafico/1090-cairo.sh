# Cairo-1.18.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/cairo.html
FONTES=(cairo-1.18.4.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
