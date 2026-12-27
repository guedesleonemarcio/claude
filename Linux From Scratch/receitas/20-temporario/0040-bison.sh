# Bison-3.8.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter07/bison.html
FONTES=(bison-3.8.2.tar.xz)

construir() {
./configure --prefix=/usr \
            --docdir=/usr/share/doc/bison-3.8.2

make

make install
}
