# Pango-1.58.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/pango.html
FONTES=(pango-1.58.2.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr            \
            --buildtype=release      \
            --wrap-mode=nofallback   \
            -D introspection=enabled \
            ..
ninja

ninja install
}
