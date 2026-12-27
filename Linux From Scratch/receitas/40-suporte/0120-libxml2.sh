# libxml2-2.15.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxml2.html
FONTES=(libxml2-2.15.3.tar.xz)

construir() {
sed -i "/'git'/,+3d" meson.build

mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release \
      -D history=enabled  \
      -D icu=disabled
ninja

ninja install

sed "s/--static/--shared/" -i /usr/bin/xml2-config
}
