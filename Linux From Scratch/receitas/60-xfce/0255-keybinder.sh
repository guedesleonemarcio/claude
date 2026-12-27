# keybinder-3.0-0.3.2 (teclas de volume do teclado)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/keybinder-3.html
FONTES=(keybinder-3.0-0.3.2.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
