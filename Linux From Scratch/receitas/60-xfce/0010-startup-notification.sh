# startup-notification-0.12
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/startup-notification.html
FONTES=(startup-notification-0.12.tar.gz)

construir() {
./configure --prefix=/usr --disable-static
make

make install
install -v -m644 -D doc/startup-notification.txt \
    /usr/share/doc/startup-notification-0.12/startup-notification.txt
}
