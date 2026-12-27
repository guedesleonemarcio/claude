# mpdecimal-4.0.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpdecimal.html
FONTES=(mpdecimal-4.0.1.tar.gz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/mpdecimal-4.0.1

make

make install
}
