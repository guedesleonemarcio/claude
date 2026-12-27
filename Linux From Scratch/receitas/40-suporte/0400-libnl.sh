# libnl-3.12.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libnl.html
FONTES=(libnl-3.12.0.tar.gz)

construir() {
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --disable-static
make

make install
}
