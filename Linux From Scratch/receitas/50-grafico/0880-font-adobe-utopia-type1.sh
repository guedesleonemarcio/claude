# font-adobe-utopia-type1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html
FONTES=(font-adobe-utopia-type1-1.0.5.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
