# libpsl-0.23.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libpsl.html
FONTES=(libpsl-0.23.3.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release

ninja

ninja install
}
