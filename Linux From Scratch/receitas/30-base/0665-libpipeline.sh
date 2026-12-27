# Libpipeline-1.5.8 (exigida pelo Man-DB)
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libpipeline.html
FONTES=(libpipeline-1.5.8.tar.gz)

construir() {
./configure --prefix=/usr
make
make install
}
