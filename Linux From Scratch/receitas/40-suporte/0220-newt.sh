# newt-0.52.25
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/newt.html
FONTES=(newt-0.52.25.tar.gz)

construir() {
sed -e '/install -m 644 $(LIBNEWT)/ s/^/#/' \
    -e '/$(LIBNEWT):/,/rv/ s/^/#/'          \
    -e 's/$(LIBNEWT)/$(LIBNEWTSH)/g'        \
    -i Makefile.in

./configure --prefix=/usr      \
            --with-gpm-support
make

make install
}
