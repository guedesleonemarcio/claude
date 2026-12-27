# VTE-0.84.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/gnome/vte.html
FONTES=(vte-0.84.1.tar.gz)
PESADO=1

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release \
      -D gtk4=false -D gnutls=false -D icu=false -D vapi=false -D docs=false ..
ninja

ninja install
rm -fv /etc/profile.d/vte.*
}
