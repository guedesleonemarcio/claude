# Wayland-1.26.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/wayland.html
FONTES=(wayland-1.26.0.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D documentation=false
ninja

ninja install
}
