# efivar-39
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/efivar.html
FONTES=(efivar-39.tar.gz efivar-39-upstream_fixes-1.patch)

construir() {
patch -Np1 -i ../efivar-39-upstream_fixes-1.patch

make ENABLE_DOCS=0

make install ENABLE_DOCS=0 LIBDIR=/usr/lib

install -vm644 docs/efivar.1 /usr/share/man/man1
install -vm644 docs/*.3      /usr/share/man/man3
}
