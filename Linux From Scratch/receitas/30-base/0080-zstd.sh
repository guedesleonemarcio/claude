# Zstd-1.5.7
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/zstd.html
FONTES=(zstd-1.5.7.tar.gz)

construir() {
make prefix=/usr

make prefix=/usr install

rm -fv /usr/lib/libzstd.a
}
