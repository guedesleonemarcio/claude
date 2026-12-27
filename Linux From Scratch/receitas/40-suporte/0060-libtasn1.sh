# libtasn1-4.21.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libtasn1.html
FONTES=(libtasn1-4.21.0.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
