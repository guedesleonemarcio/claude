# Libelf from Elfutils-0.195
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libelf.html
FONTES=(elfutils-0.195.tar.bz2)

construir() {
./configure --prefix=/usr        \
            --disable-debuginfod \
            --enable-libdebuginfod=dummy

make -C lib
make -C libelf

make -C libelf install
install -vm644 config/libelf.pc /usr/lib/pkgconfig
rm /usr/lib/libelf.a
}
