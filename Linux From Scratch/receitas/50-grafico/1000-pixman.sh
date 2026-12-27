# Pixman-0.46.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/pixman.html
FONTES=(pixman-0.46.4.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
