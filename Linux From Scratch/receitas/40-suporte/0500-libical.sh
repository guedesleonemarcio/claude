# libical-4.0.5 (exigida pelo BlueZ para trocar arquivos)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libical.html
FONTES=(libical-4.0.5.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr  \
      -D CMAKE_BUILD_TYPE=Release   \
      -D LIBICAL_STATIC=NO          \
      -D LIBICAL_GLIB=OFF           \
      -D LIBICAL_GLIB_VAPI=OFF      \
      -D LIBICAL_GOBJECT_INTROSPECTION=OFF \
      -D LIBICAL_BUILD_DOCS=OFF     \
      -D LIBICAL_BUILD_EXAMPLES=OFF \
      -D LIBICAL_JAVA_BINDINGS=OFF  \
      ..
# O livro manda usar uma tarefa só: em paralelo a compilação pode falhar.
make -j1

make install
}
