# NASM-3.02
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/nasm.html
FONTES=(nasm-3.02.tar.xz)

construir() {
./configure --prefix=/usr
make

make install
}
