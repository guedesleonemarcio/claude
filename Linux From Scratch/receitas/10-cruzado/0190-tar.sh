# Tar-1.35
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/tar.html
FONTES=(tar-1.35.tar.xz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
