# D-Bus-1.16.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/dbus.html
FONTES=(dbus-1.16.2.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup --prefix=/usr --buildtype=release --wrap-mode=nofallback ..

ninja

ninja install

ln -sfv /etc/machine-id /var/lib/dbus
}
