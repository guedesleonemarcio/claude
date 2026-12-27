# UPower-1.91.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/upower.html
FONTES=(upower-v1.91.3.tar.bz2)

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D gtk-doc=false    \
      -D man=false
ninja

ninja install
}
