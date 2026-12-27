# MPFR-4.2.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpfr.html
FONTES=(mpfr-4.2.2.tar.xz)

construir() {
./configure --prefix=/usr        \
            --disable-static     \
            --enable-thread-safe \
            --docdir=/usr/share/doc/mpfr-4.2.2

make

make install
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
make check
}
