# setxkbmap
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(setxkbmap-1.3.5.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
