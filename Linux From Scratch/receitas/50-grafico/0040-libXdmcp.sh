# libXdmcp-1.1.5
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libXdmcp.html
FONTES=(libXdmcp-1.1.5.tar.xz)

construir() {
./configure $XORG_CONFIG --docdir='${datadir}'/doc/libXdmcp-1.1.5
make

make install
}
