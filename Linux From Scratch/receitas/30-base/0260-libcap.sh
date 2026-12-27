# Libcap-2.78
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libcap.html
FONTES=(libcap-2.78.tar.xz)

construir() {
sed -i '/install -m.*STA/d' libcap/Makefile

make prefix=/usr lib=lib

make prefix=/usr lib=lib install
}
