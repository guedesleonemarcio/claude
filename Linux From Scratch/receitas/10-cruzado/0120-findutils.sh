# Findutils-4.11.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/findutils.html
FONTES=(findutils-4.11.0.tar.xz)

construir() {
./configure --prefix=/usr                   \
            --localstatedir=/var/lib/locate \
            --host=$LFS_TGT                 \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
