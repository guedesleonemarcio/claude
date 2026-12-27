# Man-DB-2.13.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/man-db.html
FONTES=(man-db-2.13.1.tar.xz)

construir() {
./configure --prefix=/usr                         \
            --docdir=/usr/share/doc/man-db-2.13.1 \
            --sysconfdir=/etc                     \
            --disable-setuid                      \
            --enable-cache-owner=bin              \
            --with-browser=/usr/bin/lynx          \
            --with-vgrind=/usr/bin/vgrind         \
            --with-grap=/usr/bin/grap

make

make install
}
