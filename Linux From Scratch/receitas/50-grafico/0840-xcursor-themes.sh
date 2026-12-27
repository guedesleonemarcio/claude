# xcursor-themes-1.0.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcursor-themes.html
FONTES=(xcursor-themes-1.0.7.tar.xz)

construir() {
./configure --prefix=/usr
make

make install
}
