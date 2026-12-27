# xev
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xev-1.2.7.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
