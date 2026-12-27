# xfce4-notifyd-0.9.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-notifyd.html
FONTES=(xfce4-notifyd-0.9.7.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
