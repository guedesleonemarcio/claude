# Grep-3.12
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/grep.html
FONTES=(grep-3.12.tar.xz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)

make

make DESTDIR=$LFS install
}
