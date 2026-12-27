# libuv-1.52.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libuv.html
FONTES=(libuv-v1.52.1.tar.gz)

construir() {
sh autogen.sh
./configure --prefix=/usr --disable-static
make

make install
}
