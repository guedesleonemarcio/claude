# gtksourceview4-4.8.4
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/gtksourceview4.html
FONTES=(gtksourceview-4.8.4.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release -D vapi=false ..
ninja

ninja install
}
