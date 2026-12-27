# libunistring-1.4.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libunistring.html
FONTES=(libunistring-1.4.2.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/libunistring-1.4.2
make

make install
}
