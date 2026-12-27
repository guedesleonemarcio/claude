# libnotify-0.8.8
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libnotify.html
FONTES=(libnotify-0.8.8.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr       \
            --buildtype=release \
            -D gtk_doc=false    \
            -D man=false        \
            -D tests=false      \
            ..
ninja

ninja install
}
