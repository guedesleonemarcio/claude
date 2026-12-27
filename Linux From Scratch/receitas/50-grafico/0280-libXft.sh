# libXft
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libXft-2.3.9.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libXft-2.3.9
make
make install
}
