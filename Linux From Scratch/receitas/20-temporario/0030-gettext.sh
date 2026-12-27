# Gettext-1.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter07/gettext.html
FONTES=(gettext-1.0.tar.xz)

construir() {
./configure --disable-shared

make

cp -v gettext-tools/src/{msgfmt,msgmerge,xgettext} /usr/bin
}
