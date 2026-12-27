# Xz-5.8.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/xz.html
FONTES=(xz-5.8.3.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/xz-5.8.3

make

make install
}
