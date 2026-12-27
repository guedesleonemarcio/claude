# usbutils-019
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/usbutils.html
FONTES=(usbutils-019.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release

ninja

ninja install
}
