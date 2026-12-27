# libndp-1.9
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libndp.html
FONTES=(libndp-1.9.tar.gz)

construir() {
./configure --prefix=/usr        \
            --sysconfdir=/etc    \
            --localstatedir=/var \
            --disable-static
make

make install
}
