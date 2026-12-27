# Fontconfig-2.18.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fontconfig.html
FONTES=(fontconfig-2.18.3.tar.xz)

construir() {
./configure --prefix=/usr        \
            --sysconfdir=/etc    \
            --localstatedir=/var \
            --disable-docs       \
            --docdir=/usr/share/doc/fontconfig-2.18.3
make

make install
}
