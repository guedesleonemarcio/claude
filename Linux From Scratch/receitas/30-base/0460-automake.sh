# Automake-1.18.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/automake.html
FONTES=(automake-1.18.1.tar.xz)

construir() {
./configure --prefix=/usr --docdir=/usr/share/doc/automake-1.18.1

make

make install
}
