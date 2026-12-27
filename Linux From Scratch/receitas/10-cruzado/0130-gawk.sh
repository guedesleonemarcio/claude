# Gawk-5.4.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/gawk.html
FONTES=(gawk-5.4.1.tar.xz)

construir() {
sed -i 's/extras//' Makefile.in

./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
