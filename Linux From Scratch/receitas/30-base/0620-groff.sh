# Groff-1.24.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/groff.html
FONTES=(groff-1.24.1.tar.gz)

construir() {
PAGE=A4 ./configure --prefix=/usr

make -j1

make install
}
