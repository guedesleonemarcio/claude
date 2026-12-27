# libxklavier-5.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libxklavier.html
FONTES=(libxklavier-5.4.tar.bz2)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
