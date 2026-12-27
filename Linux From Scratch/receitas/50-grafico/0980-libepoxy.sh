# libepoxy-1.5.10
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libepoxy.html
FONTES=(libepoxy-1.5.10.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
