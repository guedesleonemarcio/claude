# libxfce4util-4.20.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/libxfce4util.html
FONTES=(libxfce4util-4.20.1.tar.bz2)

construir() {
./configure --prefix=/usr
make

make install
}
