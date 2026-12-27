# libjpeg-turbo-3.2.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libjpeg.html
FONTES=(libjpeg-turbo-3.2.0.tar.gz)

construir() {
mkdir -p build
cd    build

cmake -D CMAKE_INSTALL_PREFIX=/usr        \
      -D CMAKE_BUILD_TYPE=RELEASE         \
      -D ENABLE_STATIC=FALSE              \
      -D CMAKE_INSTALL_DEFAULT_LIBDIR=lib \
      -D CMAKE_SKIP_INSTALL_RPATH=ON      \
      -D CMAKE_INSTALL_DOCDIR=/usr/share/doc/libjpeg-turbo-3.2.0 \
      ..
make

make install
}
