# libusb-1.0.30
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libusb.html
FONTES=(libusb-1.0.30.tar.bz2)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
