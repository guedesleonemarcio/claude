# libxfce4windowing-4.20.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/libxfce4windowing.html
FONTES=(libxfce4windowing-4.20.7.tar.bz2)

construir() {
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --enable-x11      \
            --disable-debug
make

make install
}
