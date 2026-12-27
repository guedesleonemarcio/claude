# Xorg-Server-21.1.24
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorg-server.html
FONTES=(xorg-server-21.1.24.tar.xz xorg-server-21.1.24-tearfree_backport-1.patch)

construir() {
patch -Np1 -i ../xorg-server-21.1.24-tearfree_backport-1.patch

mkdir -p build
cd    build

meson setup ..              \
      --prefix=$XORG_PREFIX \
      --localstatedir=/var  \
      -D glamor=true        \
      -D secure-rpc=false   \
      -D xkb_output_dir=/var/lib/xkb
ninja

ninja install
mkdir -pv /etc/X11/xorg.conf.d
}
