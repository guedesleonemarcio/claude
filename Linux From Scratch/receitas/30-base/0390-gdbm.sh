# GDBM-1.26
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gdbm.html
FONTES=(gdbm-1.26.tar.gz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --enable-libgdbm-compat

make

make install
}
