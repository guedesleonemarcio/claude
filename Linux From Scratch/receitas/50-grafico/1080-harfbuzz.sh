# harfBuzz-14.3.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/harfbuzz.html
FONTES=(harfbuzz-14.3.1.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..             \
      --prefix=/usr        \
      --buildtype=release  \
      -D graphite2=disabled
ninja

ninja install
}
