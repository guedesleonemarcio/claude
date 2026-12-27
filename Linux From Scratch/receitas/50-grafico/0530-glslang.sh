# glslang-16.5.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/glslang.html
FONTES=(glslang-16.5.0.tar.gz)
PESADO=1

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr     \
      -D CMAKE_BUILD_TYPE=Release      \
      -D ALLOW_EXTERNAL_SPIRV_TOOLS=ON \
      -D BUILD_SHARED_LIBS=ON          \
      -D GLSLANG_TESTS=OFF             \
      -G Ninja ..
ninja

ninja install
}
