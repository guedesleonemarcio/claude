# Autoconf-2.73
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/autoconf.html
FONTES=(autoconf-2.73.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
