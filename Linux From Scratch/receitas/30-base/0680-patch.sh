# Patch-2.8
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/patch.html
FONTES=(patch-2.8.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
