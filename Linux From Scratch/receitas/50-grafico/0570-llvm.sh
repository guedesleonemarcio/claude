# LLVM-22.1.8
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/llvm.html
FONTES=(llvm-project-22.1.8.src.tar.xz llvm-22.1.8-upstream_fix-1.patch)
PESADO=1

construir() {
# Só a biblioteca LLVM (x86 + AMDGPU), que é o que a Mesa usa; o Clang fica de fora.

patch -Np1 -i ../llvm-22.1.8-upstream_fix-1.patch

{ grep -rl '#!.*python$' . || true; } | xargs -r sed -i '1s/python$/python3/'

mkdir -pv llvm/build
cd       llvm/build

CC=gcc CXX=g++                               \
cmake -D CMAKE_INSTALL_PREFIX=/usr           \
      -D CMAKE_SKIP_INSTALL_RPATH=ON         \
      -D LLVM_ENABLE_FFI=ON                  \
      -D CMAKE_BUILD_TYPE=Release            \
      -D LLVM_BUILD_LLVM_DYLIB=ON            \
      -D LLVM_LINK_LLVM_DYLIB=ON             \
      -D LLVM_ENABLE_RTTI=ON                 \
      -D LLVM_TARGETS_TO_BUILD="host;AMDGPU" \
      -D LLVM_PARALLEL_LINK_JOBS=2           \
      -D LLVM_INCLUDE_TESTS=OFF              \
      -D LLVM_INCLUDE_EXAMPLES=OFF           \
      -D LLVM_BINUTILS_INCDIR=/usr/include   \
      -D LLVM_INCLUDE_BENCHMARKS=OFF         \
      -W no-author -G Ninja ..
ninja

ninja install
}
