# Psmisc-23.7
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/psmisc.html
FONTES=(psmisc-23.7.tar.xz)

construir() {
./configure --prefix=/usr

make

make install
}
