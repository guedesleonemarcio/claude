# libxcb-1.17.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libxcb.html
FONTES=(libxcb-1.17.0.tar.xz)

construir() {
./configure $XORG_CONFIG      \
            --without-doxygen \
            --docdir='${datadir}'/doc/libxcb-1.17.0
LC_ALL=en_US.UTF-8 make

make install
}
