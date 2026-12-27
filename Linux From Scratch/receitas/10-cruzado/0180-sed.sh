# Sed-4.10
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/sed.html
FONTES=(sed-4.10.tar.xz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)

make

make DESTDIR=$LFS install
}
