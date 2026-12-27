# BlueZ-5.87 (Bluetooth)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/bluez.html
FONTES=(bluez-5.87.tar.xz)

construir() {
./configure --prefix=/usr         \
            --sysconfdir=/etc     \
            --localstatedir=/var  \
            --enable-library      \
            --disable-cups        \
            --disable-manpages
make

make install
ln -svf ../libexec/bluetooth/bluetoothd /usr/sbin

install -v -dm755 /etc/bluetooth
install -v -m644 src/main.conf /etc/bluetooth/main.conf
}
