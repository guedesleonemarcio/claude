# SBC-2.2 (codec de áudio do Bluetooth)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/sbc.html
FONTES=(sbc-2.2.tar.xz)

construir() {
./configure --prefix=/usr --disable-static --disable-tester
make

make install
}
