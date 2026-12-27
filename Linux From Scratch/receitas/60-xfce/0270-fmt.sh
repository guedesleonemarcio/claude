# fmt-12.2.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fmt.html
FONTES=(fmt-12.2.0.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr     \
      -D CMAKE_INSTALL_LIBDIR=/usr/lib \
      -D BUILD_SHARED_LIBS=ON          \
      -D FMT_TEST=OFF                  \
      -G Ninja ..
ninja

ninja install
}
