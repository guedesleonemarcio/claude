# libyaml-0.2.5
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libyaml.html
FONTES=(yaml-0.2.5.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
}
