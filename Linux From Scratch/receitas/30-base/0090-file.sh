# File-5.48
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/file.html
FONTES=(file-5.48.tar.gz)

construir() {
./configure --prefix=/usr

make

make install
}
