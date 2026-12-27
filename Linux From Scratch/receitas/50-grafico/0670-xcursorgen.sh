# xcursorgen
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xcursorgen-1.0.9.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
