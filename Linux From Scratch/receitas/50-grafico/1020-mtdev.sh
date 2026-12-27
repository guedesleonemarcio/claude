# mtdev-1.1.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/mtdev.html
FONTES=(mtdev-1.1.7.tar.bz2)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
