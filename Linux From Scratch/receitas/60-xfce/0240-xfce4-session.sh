# xfce4-session-4.20.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/xfce4-session.html
FONTES=(xfce4-session-4.20.4.tar.bz2)

construir() {
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --disable-legacy-sm
make

make install

update-desktop-database
update-mime-database /usr/share/mime
}
