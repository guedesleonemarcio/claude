# Gperf-3.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gperf.html
FONTES=(gperf-3.3.tar.gz)

construir() {
./configure --prefix=/usr --docdir=/usr/share/doc/gperf-3.3

make

make install
}
