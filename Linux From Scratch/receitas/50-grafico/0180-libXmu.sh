# libXmu
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libXmu-1.3.1.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libXmu-1.3.1
make
make install
}
