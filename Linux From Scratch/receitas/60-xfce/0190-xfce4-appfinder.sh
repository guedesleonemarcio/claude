# xfce4-appfinder-4.20.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-appfinder.html
FONTES=(xfce4-appfinder-4.20.0.tar.bz2)

construir() {
./configure --prefix=/usr
make

make install
}
