# Gzip-1.14
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gzip.html
FONTES=(gzip-1.14.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
