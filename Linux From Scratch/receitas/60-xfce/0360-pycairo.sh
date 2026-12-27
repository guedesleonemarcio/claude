# PyCairo-1.29.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html
FONTES=(pycairo-1.29.1.tar.gz)
OPCIONAL=1

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release -D tests=false ..
ninja

ninja install
}
