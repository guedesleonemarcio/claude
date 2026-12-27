# pciutils-3.15.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/pciutils.html
FONTES=(pciutils-3.15.0.tar.gz)

construir() {
sed -r '/INSTALL/{/PCI_IDS|update-pciids /d; s/update-pciids.8//}' \
    -i Makefile

make PREFIX=/usr                \
     SHAREDIR=/usr/share/hwdata \
     SHARED=yes

make PREFIX=/usr                \
     SHAREDIR=/usr/share/hwdata \
     SHARED=yes                 \
     install install-lib

chmod -v 755 /usr/lib/libpci.so
}
