# shared-mime-info-2.5.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/shared-mime-info.html
FONTES=(shared-mime-info-2.5.1.tar.gz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr         \
            --buildtype=release   \
            -D update-mimedb=true \
            -D build-tests=false  \
            -D build-spec=false   \
            ..
ninja

ninja install
}
