# Make-4.4.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/make.html
FONTES=(make-4.4.1.tar.gz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
