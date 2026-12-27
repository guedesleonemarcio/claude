# xorgproto-2025.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorgproto.html
FONTES=(xorgproto-2025.1.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=$XORG_PREFIX ..
ninja

ninja install
}
