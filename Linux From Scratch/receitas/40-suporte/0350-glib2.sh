# GLib-2.88.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/glib2.html
FONTES=(glib-2.88.3.tar.xz glib-skip_warnings-1.patch gobject-introspection-1.86.0.tar.xz)

construir() {
patch -Np1 -i ../glib-skip_warnings-1.patch

if [ -e /usr/include/glib-2.0 ]; then
    rm -rf /usr/include/glib-2.0.old
    mv -vf /usr/include/glib-2.0{,.old}
fi

mkdir -p build
cd    build

meson setup ..                  \
      --prefix=/usr             \
      --buildtype=release       \
      -D introspection=disabled \
      -D glib_debug=disabled    \
      -D man-pages=disabled     \
      -D sysprof=disabled
ninja

ninja install

tar xf ../../gobject-introspection-1.86.0.tar.xz

meson setup gobject-introspection-1.86.0 gi-build \
            --prefix=/usr --buildtype=release
ninja -C gi-build

ninja -C gi-build install

meson configure -D introspection=enabled
ninja

ninja install
}
