# encodings
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html
FONTES=(encodings-1.1.0.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
