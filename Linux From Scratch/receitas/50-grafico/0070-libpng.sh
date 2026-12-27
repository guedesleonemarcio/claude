# libpng-1.6.58
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libpng.html
FONTES=(libpng-1.6.58.tar.xz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
install -vDm644 README libpng-manual.txt -t /usr/share/doc/libpng-1.6.58
}
