# Opus-1.6.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/opus.html
FONTES=(opus-1.6.1.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup ..              \
      --prefix=/usr         \
      --buildtype=release   \
      -D docs=disabled      \
      -D tests=disabled     \
      -D extra-programs=disabled
ninja

ninja install
}
