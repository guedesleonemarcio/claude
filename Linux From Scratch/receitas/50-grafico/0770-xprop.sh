# xprop
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xprop-1.2.8.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
