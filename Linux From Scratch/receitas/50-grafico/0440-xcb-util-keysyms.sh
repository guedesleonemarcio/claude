# xcb-util-keysyms
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-utilities.html
FONTES=(xcb-util-keysyms-0.4.1.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
