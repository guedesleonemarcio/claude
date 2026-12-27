# duktape-2.7.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/duktape.html
FONTES=(duktape-2.7.0.tar.xz)

construir() {
sed -i 's/-Os/-O2/' Makefile.sharedlibrary
make -f Makefile.sharedlibrary INSTALL_PREFIX=/usr

make -f Makefile.sharedlibrary INSTALL_PREFIX=/usr install
}
