# Nano-9.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/nano.html
FONTES=(nano-9.2.tar.xz)
OPCIONAL=1

construir() {
./configure --prefix=/usr     \
            --sysconfdir=/etc \
            --enable-utf8     \
            --docdir=/usr/share/doc/nano-9.2
make

make install
install -v -m644 doc/{nano.html,sample.nanorc} /usr/share/doc/nano-9.2
}
