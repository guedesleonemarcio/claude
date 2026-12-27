# Procps-ng-4.0.7
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/procps-ng.html
FONTES=(procps-ng-4.0.7.tar.xz)

construir() {
./configure --prefix=/usr                           \
            --docdir=/usr/share/doc/procps-ng-4.0.7 \
            --disable-static                        \
            --disable-kill                          \
            --enable-watch8bit                      \
            --with-systemd

make

make install
}
