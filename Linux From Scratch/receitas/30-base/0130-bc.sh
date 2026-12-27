# Bc-7.0.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/bc.html
FONTES=(bc-7.0.3.tar.xz)

construir() {
CC='gcc -std=c99' ./configure --prefix=/usr -G -O3 -r

make

make install
}
