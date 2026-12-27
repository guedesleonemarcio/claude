# Man-pages-6.18
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/man-pages.html
FONTES=(man-pages-6.18.tar.xz)

construir() {
rm -fv man3/crypt*

make -R GIT=false prefix=/usr install
}
