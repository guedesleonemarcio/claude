# libvorbis-1.3.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libvorbis.html
FONTES=(libvorbis-1.3.7.tar.xz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
install -v -m644 doc/Vorbis* /usr/share/doc/libvorbis-1.3.7
}
