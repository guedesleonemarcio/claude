# alsa-lib-1.2.16.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/alsa-lib.html
FONTES=(alsa-lib-1.2.16.1.tar.bz2)

construir() {
./configure
make

make install
}
