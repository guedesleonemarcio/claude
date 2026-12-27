# MPC-1.4.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpc.html
FONTES=(mpc-1.4.1.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --docdir=/usr/share/doc/mpc-1.4.1

make

make install
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
make check
}
