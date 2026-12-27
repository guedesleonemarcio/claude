# Libffi-3.8.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libffi.html
FONTES=(libffi-3.8.0.tar.gz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --with-gcc-arch=x86-64

make

make install
}
