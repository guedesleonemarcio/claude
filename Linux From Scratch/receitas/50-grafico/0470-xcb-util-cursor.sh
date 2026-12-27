# xcb-util-cursor
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-utilities.html
FONTES=(xcb-util-cursor-0.1.6.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
