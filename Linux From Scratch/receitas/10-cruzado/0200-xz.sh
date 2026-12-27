# Xz-5.8.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/xz.html
FONTES=(xz-5.8.3.tar.xz)

construir() {
./configure --prefix=/usr                     \
            --host=$LFS_TGT                   \
            --build=$(build-aux/config.guess) \
            --disable-static                  \
            --docdir=/usr/share/doc/xz-5.8.3

make

make DESTDIR=$LFS install

rm -fv $LFS/usr/lib/liblzma.la
}
