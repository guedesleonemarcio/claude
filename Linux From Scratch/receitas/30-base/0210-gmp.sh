# GMP-6.3.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gmp.html
FONTES=(gmp-6.3.0.tar.xz)

construir() {
# --host=none: sem isso a GMP usaria instruções exclusivas da CPU desta VM.

sed -i '/long long t1;/,+1s/()/(...)/' configure

./configure --prefix=/usr    \
            --enable-cxx     \
            --host=none-linux-gnu \
            --disable-static \
            --docdir=/usr/share/doc/gmp-6.3.0

make

make install
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
make check
}
