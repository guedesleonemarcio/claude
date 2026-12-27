# dosfstools-4.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/dosfstools.html
FONTES=(dosfstools-4.2.tar.gz)

construir() {
./configure --prefix=/usr            \
            --enable-compat-symlinks \
            --mandir=/usr/share/man  \
            --docdir=/usr/share/doc/dosfstools-4.2
make

make install
}
