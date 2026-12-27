# Linux-7.1.8 API Headers
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter05/linux-headers.html
FONTES=(linux-7.1.8.tar.xz)

construir() {
make mrproper

make headers
find usr/include -type f ! -name '*.h' -delete
cp -rv usr/include $LFS/usr
}
