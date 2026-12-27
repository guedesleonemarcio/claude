# Gawk-5.4.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gawk.html
FONTES=(gawk-5.4.1.tar.xz)

construir() {
sed -i 's/extras//' Makefile.in

./configure --prefix=/usr

make

rm -f /usr/bin/gawk-5.4.1
make install

ln -sfv gawk.1 /usr/share/man/man1/awk.1
}
