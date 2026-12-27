# E2fsprogs-1.47.4
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/e2fsprogs.html
FONTES=(e2fsprogs-1.47.4.tar.gz)

construir() {
mkdir -pv build
cd       build

../configure --prefix=/usr       \
             --sysconfdir=/etc   \
             --enable-elf-shlibs \
             --disable-libblkid  \
             --disable-libuuid   \
             --disable-uuidd     \
             --disable-fsck

make

make install

rm -fv /usr/lib/{libcom_err,libe2p,libext2fs,libss}.a
}
