# hwdata-0.410
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/hwdata.html
FONTES=(hwdata-0.410.tar.gz)

construir() {
./configure --prefix=/usr --disable-blacklist

make install
}
