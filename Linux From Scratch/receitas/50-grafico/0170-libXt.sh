# libXt
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html
FONTES=(libXt-1.3.1.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libXt-1.3.1 \
            --with-appdefaultdir=/etc/X11/app-defaults
make
make install
}
