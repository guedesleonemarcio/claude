# Lz4-1.10.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/lz4.html
FONTES=(lz4-1.10.0.tar.gz)

construir() {
make BUILD_STATIC=no PREFIX=/usr

make BUILD_STATIC=no PREFIX=/usr install
}
