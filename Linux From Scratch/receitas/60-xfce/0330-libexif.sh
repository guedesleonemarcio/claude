# libexif-0.6.26
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libexif.html
FONTES=(libexif-0.6.26.tar.bz2)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --with-doc-dir=/usr/share/doc/libexif-0.6.26
make

make install
}
