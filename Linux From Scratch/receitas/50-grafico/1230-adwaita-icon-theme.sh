# adwaita-icon-theme-50.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/adwaita-icon-theme.html
FONTES=(adwaita-icon-theme-50.0.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr ..
ninja

rm -rf /usr/share/icons/Adwaita/
ninja install
}
