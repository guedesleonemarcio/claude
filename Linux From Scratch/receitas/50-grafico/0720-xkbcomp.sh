# xkbcomp
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xkbcomp-1.5.0.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
