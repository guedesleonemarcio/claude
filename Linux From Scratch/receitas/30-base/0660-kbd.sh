# Kbd-2.10.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/kbd.html
FONTES=(kbd-2.10.0.tar.xz kbd-2.10.0-backspace-1.patch)

construir() {
patch -Np1 -i ../kbd-2.10.0-backspace-1.patch

sed -i '/RESIZECONS_PROGS=/s/yes/no/' configure
sed -i 's/resizecons.8 //' docs/man/man8/Makefile.in

./configure --prefix=/usr --disable-vlock

make

make install
}
