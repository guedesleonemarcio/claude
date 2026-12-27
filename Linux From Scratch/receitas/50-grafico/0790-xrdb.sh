# xrdb
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xrdb-1.2.3.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
