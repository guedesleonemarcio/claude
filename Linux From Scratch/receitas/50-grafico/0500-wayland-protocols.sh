# Wayland-Protocols-1.49
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/wayland-protocols.html
FONTES=(wayland-protocols-1.49.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
