# IPRoute2-7.1.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/iproute2.html
FONTES=(iproute2-7.1.0.tar.xz)

construir() {
sed -i /ARPD/d Makefile
rm -fv man/man8/arpd.8

make NETNS_RUN_DIR=/run/netns

make SBINDIR=/usr/sbin install
}
