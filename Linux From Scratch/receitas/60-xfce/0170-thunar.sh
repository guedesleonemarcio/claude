# thunar-4.20.9
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/thunar.html
FONTES=(thunar-4.20.9.tar.bz2)

construir() {
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --docdir=/usr/share/doc/thunar-4.20.9
make

make install
}
