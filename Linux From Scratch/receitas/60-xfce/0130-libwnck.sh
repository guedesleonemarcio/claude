# libwnck-43.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/libwnck.html
FONTES=(libwnck-43.3.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
