# fast_float-8.2.10
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fast_float.html
FONTES=(fast_float-8.2.10.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr \
      -D CMAKE_BUILD_TYPE=Release  \
      -G Ninja ..

ninja install
}
