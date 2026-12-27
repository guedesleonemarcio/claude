# Popt-1.19
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/popt.html
FONTES=(popt-1.19.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
