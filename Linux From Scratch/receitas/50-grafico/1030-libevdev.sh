# libevdev
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html
FONTES=(libevdev-1.13.6.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..                  \
      --prefix=$XORG_PREFIX     \
      --buildtype=release       \
      -D documentation=disabled \
      -D tests=disabled
ninja
ninja install
}
