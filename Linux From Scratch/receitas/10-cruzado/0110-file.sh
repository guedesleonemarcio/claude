# File-5.48
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/file.html
FONTES=(file-5.48.tar.gz)

construir() {
mkdir -p build
pushd build
  ../configure --disable-bzlib      \
               --disable-libseccomp \
               --disable-xzlib      \
               --disable-zlib
  make
popd

./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess)

make FILE_COMPILE=$(pwd)/build/src/file

make DESTDIR=$LFS install

rm -fv $LFS/usr/lib/libmagic.la
}
