# M4-1.4.21
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/m4.html
FONTES=(m4-1.4.21.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
