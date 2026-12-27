# Gzip-1.14
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/gzip.html
FONTES=(gzip-1.14.tar.xz)

construir() {
./configure --prefix=/usr --host=$LFS_TGT

make

make DESTDIR=$LFS install
}
