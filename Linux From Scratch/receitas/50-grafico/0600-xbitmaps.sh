# xbitmaps-1.1.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xbitmaps.html
FONTES=(xbitmaps-1.1.4.tar.xz)

construir() {
./configure $XORG_CONFIG

make install
}
