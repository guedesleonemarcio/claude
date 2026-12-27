# Xfdesktop-4.20.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfdesktop.html
FONTES=(xfdesktop-4.20.2.tar.bz2)

construir() {
./configure --prefix=/usr
make

make install
}
