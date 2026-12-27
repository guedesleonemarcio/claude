# mkfontscale
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(mkfontscale-1.2.4.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
