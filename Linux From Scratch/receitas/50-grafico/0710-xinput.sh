# xinput
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xinput-1.6.4.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
