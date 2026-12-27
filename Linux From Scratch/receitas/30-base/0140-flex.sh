# Flex-2.6.4
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/flex.html
FONTES=(flex-2.6.4.tar.gz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/flex-2.6.4

make

make install

ln -sfv flex   /usr/bin/lex
ln -sfv flex.1 /usr/share/man/man1/lex.1
}
