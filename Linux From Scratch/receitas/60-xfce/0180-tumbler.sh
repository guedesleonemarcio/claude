# tumbler-4.20.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/tumbler.html
FONTES=(tumbler-4.20.2.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
