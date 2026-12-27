# libsndfile-1.2.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libsndfile.html
FONTES=(libsndfile-1.2.2.tar.xz)

construir() {
sed -i '/typedef enum/,/bool ;/d' src/ALAC/alac_{en,de}coder.c

./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/libsndfile-1.2.2
make

make install
}
