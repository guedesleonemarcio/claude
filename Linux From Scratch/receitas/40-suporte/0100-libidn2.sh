# libidn2-2.3.8
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libidn2.html
FONTES=(libidn2-2.3.8.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
