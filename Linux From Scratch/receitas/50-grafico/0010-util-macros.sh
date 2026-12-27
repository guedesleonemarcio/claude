# util-macros-1.20.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/util-macros.html
FONTES=(util-macros-1.20.2.tar.xz)

construir() {
./configure $XORG_CONFIG

make install
}
