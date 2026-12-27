# Less-704
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/less.html
FONTES=(less-704.tar.gz)

construir() {
./configure --prefix=/usr --sysconfdir=/etc

make

make install
}
