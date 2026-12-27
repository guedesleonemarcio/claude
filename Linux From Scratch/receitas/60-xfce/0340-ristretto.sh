# ristretto-0.14.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/xfce/ristretto.html
FONTES=(ristretto-0.14.0.tar.xz)
OPCIONAL=1

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
