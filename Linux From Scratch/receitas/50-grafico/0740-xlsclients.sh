# xlsclients
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html
FONTES=(xlsclients-1.1.6.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
