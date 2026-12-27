# alsa-utils-1.2.16
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/alsa-utils.html
FONTES=(alsa-utils-1.2.16.tar.bz2)

construir() {
./configure --disable-alsaconf \
            --disable-bat      \
            --disable-xmlto    \
            --with-curses=ncursesw
make

make install
}
