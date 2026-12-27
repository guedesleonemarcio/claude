# libogg-1.3.6
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libogg.html
FONTES=(libogg-1.3.6.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/libogg-1.3.6
make

make install
}
