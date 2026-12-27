# SPIRV-Tools-1.4.357.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/spirv-tools.html
FONTES=(SPIRV-Tools-vulkan-sdk-1.4.357.0.tar.gz)
PESADO=1

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr     \
      -D CMAKE_BUILD_TYPE=Release      \
      -D SPIRV_WERROR=OFF              \
      -D BUILD_SHARED_LIBS=ON          \
      -D SPIRV_TOOLS_BUILD_STATIC=OFF  \
      -D SPIRV-Headers_SOURCE_DIR=/usr \
      -G Ninja ..
ninja

ninja install
}
