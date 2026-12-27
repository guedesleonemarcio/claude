# libarchive-3.8.9
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libarchive.html
FONTES=(libarchive-3.8.9.tar.xz)

construir() {
./configure --prefix=/usr --disable-static
make

make install

ln -sfv bsdunzip /usr/bin/unzip
}
