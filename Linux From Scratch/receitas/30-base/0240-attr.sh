# Attr-2.6.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/attr.html
FONTES=(attr-2.6.0.tar.gz)

construir() {
./configure --prefix=/usr     \
            --disable-static  \
            --sysconfdir=/etc \
            --docdir=/usr/share/doc/attr-2.6.0

make

make install
}
