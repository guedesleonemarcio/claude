# gdk-pixbuf-2.44.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/gdk-pixbuf.html
FONTES=(gdk-pixbuf-2.44.7.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..                \
      --prefix=/usr           \
      --buildtype=release     \
      -D png=enabled          \
      -D gif=enabled          \
      -D others=enabled       \
      -D jpeg=enabled         \
      -D tiff=disabled        \
      -D thumbnailer=disabled \
      -D man=false            \
      --wrap-mode=nofallback  \
      -D glycin=disabled
ninja

ninja install

gdk-pixbuf-query-loaders --update-cache
}
