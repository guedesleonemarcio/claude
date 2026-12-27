# xfce4-power-manager-4.20.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-power-manager.html
FONTES=(xfce4-power-manager-4.20.1.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
