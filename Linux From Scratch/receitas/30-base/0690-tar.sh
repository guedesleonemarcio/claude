# Tar-1.35
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/tar.html
FONTES=(tar-1.35.tar.xz tar-1.35-acl_fix-1.patch)

construir() {
patch -Np1 -i ../tar-1.35-acl_fix-1.patch

FORCE_UNSAFE_CONFIGURE=1  \
./configure --prefix=/usr

make

make install
make -C doc install-html docdir=/usr/share/doc/tar-1.35
}
