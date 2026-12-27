# Blueman-2.4.6 (janela para parear e usar aparelhos Bluetooth)
# Fora do livro. Sem ele, o Bluetooth continua funcionando pelo bluetoothctl.
FONTES=(blueman-2.4.6.tar.xz)
OPCIONAL=1

construir() {
./configure --prefix=/usr        \
            --sysconfdir=/etc    \
            --localstatedir=/var \
            --libexecdir=/usr/libexec \
            --disable-static     \
            --disable-schemas-compile \
            --disable-runtime-deps-check
make

make install
glib-compile-schemas /usr/share/glib-2.0/schemas
}
