# nghttp2-1.70.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/nghttp2.html
FONTES=(nghttp2-1.70.0.tar.xz)

construir() {
./configure --prefix=/usr     \
            --disable-static  \
            --enable-lib-only \
            --docdir=/usr/share/doc/nghttp2-1.70.0
make

make install
}
