# ISO Codes-4.20.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/iso-codes.html
FONTES=(iso-codes-v4.20.1.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr ..
ninja

ninja install
}
