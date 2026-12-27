# Libtool-2.6.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libtool.html
FONTES=(libtool-2.6.2.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
