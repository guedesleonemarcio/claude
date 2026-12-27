# FLAC-1.5.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/flac.html
FONTES=(flac-1.5.0.tar.xz)

construir() {
./configure --prefix=/usr            \
            --disable-static         \
            --disable-thorough-tests \
            --docdir=/usr/share/doc/flac-1.5.0
make

make install
}
