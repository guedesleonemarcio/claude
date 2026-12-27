# xcb-util-wm
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-utilities.html
FONTES=(xcb-util-wm-0.4.2.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
