# WirePlumber-0.5.15 (escolhe as saídas e entradas de som do PipeWire)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/wireplumber.html
FONTES=(wireplumber-0.5.15.tar.bz2)

construir() {
mkdir -p build
cd    build

meson setup ..                \
      --prefix=/usr           \
      --buildtype=release     \
      -D system-lua=true      \
      -D elogind=disabled     \
      -D introspection=disabled \
      -D doc=disabled         \
      -D tests=false          \
      -D dbus-tests=false
ninja

ninja install
}
