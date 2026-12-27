# xcb-util-renderutil
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-utilities.html
FONTES=(xcb-util-renderutil-0.3.10.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
