# libXau-1.0.12
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libXau.html
FONTES=(libXau-1.0.12.tar.xz)

construir() {
./configure $XORG_CONFIG
make

make install
}
