# Xdg-user-dirs-0.20
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/xdg-user-dirs.html
FONTES=(xdg-user-dirs-v0.20.tar.gz)
OPCIONAL=1

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr       \
            --buildtype=release \
            -D docs=false       \
            ..
ninja

ninja install
}
