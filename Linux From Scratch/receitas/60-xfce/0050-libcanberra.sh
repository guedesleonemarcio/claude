# libcanberra-0.30
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libcanberra.html
FONTES=(libcanberra-0.30.tar.xz libcanberra-0.30-wayland-1.patch)

construir() {
patch -Np1 -i ../libcanberra-0.30-wayland-1.patch

./configure --prefix=/usr --disable-oss
make

make docdir=/usr/share/doc/libcanberra-0.30 install
}
