# Binutils-2.47
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/binutils.html
FONTES=(binutils-2.47.tar.xz)

construir() {
mkdir -pv build
cd       build

../configure --prefix=/usr       \
             --sysconfdir=/etc   \
             --enable-ld=default \
             --enable-plugins    \
             --enable-shared     \
             --disable-werror    \
             --enable-64-bit-bfd \
             --enable-new-dtags  \
             --with-system-zlib  \
             --with-lib-path=/usr/lib \
             --enable-default-hash-style=gnu

make tooldir=/usr

make tooldir=/usr install

rm -rfv /usr/lib/lib{bfd,ctf,ctf-nobfd,gprofng,opcodes,sframe}.a \
        /usr/share/doc/gprofng/
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
make -k check
}
