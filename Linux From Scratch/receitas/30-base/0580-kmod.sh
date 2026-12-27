# Kmod-34.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/kmod.html
FONTES=(kmod-34.2.tar.xz)

construir() {
mkdir -p build
cd       build

meson setup --prefix=/usr ..    \
            --buildtype=release \
            -D manpages=false

ninja

ninja install
}
