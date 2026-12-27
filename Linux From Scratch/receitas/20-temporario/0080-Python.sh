# Python-3.14.7
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter07/Python.html
FONTES=(Python-3.14.7.tar.xz)

construir() {
./configure --prefix=/usr       \
            --enable-shared     \
            --without-ensurepip \
            --without-static-libpython

make

make install
}
