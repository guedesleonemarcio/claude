# Vulkan-Headers-1.4.357.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/vulkan-headers.html
FONTES=(Vulkan-Headers-vulkan-sdk-1.4.357.0.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr -G Ninja ..
ninja

ninja install
}
