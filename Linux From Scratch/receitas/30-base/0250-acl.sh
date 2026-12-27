# Acl-2.4.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/acl.html
FONTES=(acl-2.4.0.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/acl-2.4.0

make

make install
}
