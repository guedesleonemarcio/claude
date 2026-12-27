# Bash-5.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/bash.html
FONTES=(bash-5.3.tar.gz)

construir() {
./configure --prefix=/usr                      \
            --build=$(sh support/config.guess) \
            --host=$LFS_TGT                    \
            --without-bash-malloc              \
            --docdir=/usr/share/doc/bash-5.3

make

make DESTDIR=$LFS install

ln -sfv bash $LFS/bin/sh
}
