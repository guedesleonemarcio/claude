# xinit-1.4.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xinit.html
FONTES=(xinit-1.4.4.tar.xz)

construir() {
./configure $XORG_CONFIG --with-xinitdir=/etc/X11/app-defaults
make

make install
ldconfig
}
