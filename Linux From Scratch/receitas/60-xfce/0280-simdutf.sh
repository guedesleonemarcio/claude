# simdutf-9.0.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/simdutf.html
FONTES=(simdutf-9.0.0.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr  \
      -D CMAKE_BUILD_TYPE=Release   \
      -D BUILD_SHARED_LIBS=ON       \
      -G Ninja ..
ninja

ninja install
}
