# desktop-file-utils-0.28
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/desktop-file-utils.html
FONTES=(desktop-file-utils-0.28.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install

install -vdm755 /usr/share/applications
update-desktop-database /usr/share/applications
}
