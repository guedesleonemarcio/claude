# libxkbcommon-1.13.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxkbcommon.html
FONTES=(libxkbcommon-1.13.2.tar.gz libxkbcommon-1.13.2-upstream_fix-1.patch)

construir() {
patch -Np1 -i ../libxkbcommon-1.13.2-upstream_fix-1.patch

mkdir -p build
cd    build

meson setup ..             \
      --prefix=/usr        \
      --buildtype=release  \
      -D enable-docs=false
ninja

ninja install
}
