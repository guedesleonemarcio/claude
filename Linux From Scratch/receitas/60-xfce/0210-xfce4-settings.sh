# xfce4-settings-4.20.5
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-settings.html
FONTES=(xfce4-settings-4.20.5.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
