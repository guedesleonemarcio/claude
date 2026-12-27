# at-spi2-core-2.60.6
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/at-spi2-core.html
FONTES=(at-spi2-core-2.60.6.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..                  \
      --prefix=/usr             \
      --buildtype=release       \
      -D gtk2_atk_adaptor=false
ninja

ninja install
}
