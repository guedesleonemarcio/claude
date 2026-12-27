# Xfwm4-4.20.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfwm4.html
FONTES=(xfwm4-4.20.0.tar.bz2)

construir() {
./configure --prefix=/usr
make

make install
}
