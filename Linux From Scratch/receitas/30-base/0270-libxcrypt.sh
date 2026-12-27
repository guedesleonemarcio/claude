# Libxcrypt-4.5.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libxcrypt.html
FONTES=(libxcrypt-4.5.2.tar.xz)

construir() {
sed -i '/strchr/s/const//' lib/crypt-{sm3,gost}-yescrypt.c

./configure --prefix=/usr                \
            --enable-hashes=strong,glibc \
            --enable-obsolete-api=no     \
            --disable-static             \
            --disable-failure-tokens

make

make install
}
