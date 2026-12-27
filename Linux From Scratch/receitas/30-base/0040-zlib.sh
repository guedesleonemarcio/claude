# Zlib-1.3.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/zlib.html
FONTES=(zlib-1.3.2.tar.gz)

construir() {
./configure --prefix=/usr

make

make install

rm -fv /usr/lib/libz.a
}
