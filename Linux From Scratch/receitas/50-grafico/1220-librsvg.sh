# librsvg-2.62.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/librsvg.html
FONTES=(librsvg-2.62.3.tar.xz)
PESADO=1

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release -D docs=disabled ..
ninja

ninja install
}
