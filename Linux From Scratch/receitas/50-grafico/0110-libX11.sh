# libX11
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libX11-1.8.13.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libX11-1.8.13
make
make install
}
