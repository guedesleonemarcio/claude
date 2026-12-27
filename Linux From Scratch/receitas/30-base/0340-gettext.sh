# Gettext-1.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gettext.html
FONTES=(gettext-1.0.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/gettext-1.0

make

make install
chmod -v 0755 /usr/lib/preloadable_libintl.so
}
