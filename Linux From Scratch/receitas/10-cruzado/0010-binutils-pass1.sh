# Binutils-2.47 - Pass 1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter05/binutils-pass1.html
FONTES=(binutils-2.47.tar.xz)

construir() {
mkdir -pv build
cd       build

../configure --prefix=$LFS/tools \
             --with-sysroot=$LFS \
             --target=$LFS_TGT   \
             --disable-nls       \
             --enable-gprofng=no \
             --disable-werror    \
             --enable-new-dtags  \
             --enable-default-hash-style=gnu

make

make install
}
