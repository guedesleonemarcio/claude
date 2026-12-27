# xcb-util-0.4.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-util.html
FONTES=(xcb-util-0.4.1.tar.xz)

construir() {
./configure $XORG_CONFIG
make

make install
}
