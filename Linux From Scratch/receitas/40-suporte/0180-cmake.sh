# CMake-4.4.2
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/cmake.html
FONTES=(cmake-4.4.2.tar.gz)
PESADO=1

construir() {
sed -i '/"lib64"/s/64//' Modules/GNUInstallDirs.cmake

./bootstrap --parallel="$NUCLEOS" --prefix=/usr        \
            --system-libs        \
            --mandir=/share/man  \
            --no-system-jsoncpp  \
            --no-system-cppdap   \
            --no-system-librhash \
            --docdir=/share/doc/cmake-4.4.2
make

make install
}
