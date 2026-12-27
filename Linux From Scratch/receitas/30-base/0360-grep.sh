# Grep-3.12
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/grep.html
FONTES=(grep-3.12.tar.xz)

construir() {
sed -i "s/echo/#echo/" src/egrep.sh

./configure --prefix=/usr

make

make install
}
