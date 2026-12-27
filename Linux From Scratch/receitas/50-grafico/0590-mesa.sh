# Mesa-26.1.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/mesa.html
FONTES=(mesa-26.1.7.tar.xz mesa-add_xdemos-5.patch)
PESADO=1

construir() {
# radeonsi (OpenGL) e amd/RADV (Vulkan) atendem a RX 580; os demais são para VMs.

patch -Np1 -i ../mesa-add_xdemos-5.patch

mkdir -p build
cd    build

meson setup ..                 \
      --prefix=$XORG_PREFIX    \
      --buildtype=release      \
      -D platforms=x11,wayland \
      -D gallium-drivers=radeonsi,r600,svga,virgl,softpipe,llvmpipe \
      -D vulkan-drivers=amd,swrast \
      -D valgrind=disabled     \
      -D video-codecs=all      \
      -D llvm=enabled          \
      -D gallium-va=enabled    \
      -D gallium-rusticl=false \
      -D libunwind=disabled

ninja

ninja install
}
