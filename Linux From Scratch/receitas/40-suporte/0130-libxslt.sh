# libxslt-1.1.45
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxslt.html
FONTES=(libxslt-1.1.45.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --without-python \
            --docdir=/usr/share/doc/libxslt-1.1.45
make

make install
}
