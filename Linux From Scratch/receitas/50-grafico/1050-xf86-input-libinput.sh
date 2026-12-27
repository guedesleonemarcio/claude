# xf86-input-libinput
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html
FONTES=(xf86-input-libinput-1.5.0.tar.xz)

construir() {
./configure $XORG_CONFIG
make
make install
}
