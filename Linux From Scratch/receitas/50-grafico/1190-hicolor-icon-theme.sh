# hicolor-icon-theme-0.18
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/hicolor-icon-theme.html
FONTES=(hicolor-icon-theme-0.18.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install
}
