# FreeType-2.14.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/freetype2.html
FONTES=(freetype-2.14.3.tar.xz)

construir() {
sed -ri "s:.*(AUX_MODULES.*valid):\1:" modules.cfg

sed -r "s:.*(#.*SUBPIXEL_RENDERING) .*:\1:" \
    -i include/freetype/config/ftoption.h

./configure --prefix=/usr            \
            --disable-static         \
            --enable-freetype-config \
            --with-harfbuzz=dynamic
make

make install
}
