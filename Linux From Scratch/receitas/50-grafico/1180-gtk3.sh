# GTK-3.24.52
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/gtk3.html
FONTES=(gtk-3.24.52.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D man=false        \
      -D broadway_backend=false
ninja

ninja install

gtk-query-immodules-3.0 --update-cache

glib-compile-schemas /usr/share/glib-2.0/schemas
}
