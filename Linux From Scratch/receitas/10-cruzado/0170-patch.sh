# Patch-2.8
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/patch.html
FONTES=(patch-2.8.tar.xz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
