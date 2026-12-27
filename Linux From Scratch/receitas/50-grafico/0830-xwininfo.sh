# xwininfo
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xwininfo-1.1.7.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
