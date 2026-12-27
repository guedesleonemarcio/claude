# iw-6.17
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/iw.html
FONTES=(iw-6.17.tar.xz)

construir() {
sed -i "/INSTALL.*gz/s/.gz//" Makefile
make

make install
}
