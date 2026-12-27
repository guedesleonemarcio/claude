# libinput
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html
FONTES=(libinput-1.31.3.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup ..              \
      --prefix=$XORG_PREFIX \
      --buildtype=release   \
      -D debug-gui=false    \
      -D tests=false        \
      -D libwacom=false     \
      -D udev-dir=/usr/lib/udev
ninja
ninja install
}
