# xcb-proto-1.17.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-proto.html
FONTES=(xcb-proto-1.17.0.tar.xz)

construir() {
PYTHON=python3 ./configure $XORG_CONFIG

make install
}
