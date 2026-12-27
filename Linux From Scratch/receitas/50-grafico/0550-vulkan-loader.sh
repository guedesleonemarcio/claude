# Vulkan-Loader-1.4.357.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/vulkan-loader.html
FONTES=(Vulkan-Loader-vulkan-sdk-1.4.357.0.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr   \
      -D CMAKE_BUILD_TYPE=Release    \
      -D CMAKE_SKIP_INSTALL_RPATH=ON \
      -G Ninja ..
ninja

ninja install
}
