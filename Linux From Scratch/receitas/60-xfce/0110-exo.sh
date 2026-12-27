# Exo-4.20.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/exo.html
FONTES=(exo-4.20.0.tar.bz2)

construir() {
./configure --prefix=/usr --sysconfdir=/etc
make

make install
}
