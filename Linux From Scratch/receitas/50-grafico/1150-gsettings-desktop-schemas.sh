# gsettings-desktop-schemas-50.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/gnome/gsettings-desktop-schemas.html
FONTES=(gsettings-desktop-schemas-50.1.tar.xz)

construir() {
sed -i -r 's:"(/system):"/org/gnome\1:g' schemas/*.in

mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release ..
ninja

ninja install

glib-compile-schemas /usr/share/glib-2.0/schemas
}
