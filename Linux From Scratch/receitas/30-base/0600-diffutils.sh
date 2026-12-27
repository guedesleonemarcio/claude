# Diffutils-3.12
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/diffutils.html
FONTES=(diffutils-3.12.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
