# libXcursor
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libXcursor-1.2.3.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libXcursor-1.2.3
make
make install
}
