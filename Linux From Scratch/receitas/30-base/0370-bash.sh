# Bash-5.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/bash.html
FONTES=(bash-5.3.tar.gz)

construir() {
./configure --prefix=/usr             \
            --without-bash-malloc     \
            --with-installed-readline \
            --docdir=/usr/share/doc/bash-5.3

make

make install
}
