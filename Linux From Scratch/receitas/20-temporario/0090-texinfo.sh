# Texinfo-7.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter07/texinfo.html
FONTES=(texinfo-7.3.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
