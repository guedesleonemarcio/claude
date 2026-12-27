# xdpyinfo
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xdpyinfo-1.4.0.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
