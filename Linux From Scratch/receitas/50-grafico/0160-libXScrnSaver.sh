# libXScrnSaver
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libXScrnSaver-1.2.5.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libXScrnSaver-1.2.5
make
make install
}
