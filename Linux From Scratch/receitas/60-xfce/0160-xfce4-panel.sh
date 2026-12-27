# xfce4-panel-4.20.8
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-panel.html
FONTES=(xfce4-panel-4.20.8.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
