# FriBidi-1.0.16
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fribidi.html
FONTES=(fribidi-1.0.16.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
