# Expect-5.45.4
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/expect.html
FONTES=(expect5.45.4.tar.gz expect-5.45.4-gcc15-1.patch)

construir() {
patch -Np1 -i ../expect-5.45.4-gcc15-1.patch

./configure --prefix=/usr           \
            --with-tcl=/usr/lib     \
            --enable-shared         \
            --disable-rpath         \
            --mandir=/usr/share/man \
            --with-tclinclude=/usr/include

make

make install
ln -sfv expect5.45.4/libexpect5.45.4.so /usr/lib
}
