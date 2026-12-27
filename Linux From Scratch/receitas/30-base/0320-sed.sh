# Sed-4.10
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/sed.html
FONTES=(sed-4.10.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
