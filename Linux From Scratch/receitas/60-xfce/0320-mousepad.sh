# mousepad-0.7.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/mousepad.html
FONTES=(mousepad-0.7.0.tar.xz)
OPCIONAL=1

construir() {
mkdir -p build
cd    build

meson setup ..            \
      --prefix=/usr       \
      --buildtype=release

ninja

ninja install
}
