# Pkgconf-3.0.5
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/pkgconf.html
FONTES=(pkgconf-3.0.5.tar.xz meson-1.12.0.tar.gz)

construir() {
tar -xf ../meson-1.12.0.tar.gz

mkdir -p build
cd    build

python3 ../meson-1.12.0/meson.py setup --prefix=/usr --buildtype=release ..

ninja

ninja install
mv /usr/share/doc/pkgconf{,-3.0.5}

ln -sfv pkgconf   /usr/bin/pkg-config
ln -sfv pkgconf.1 /usr/share/man/man1/pkg-config.1
}
