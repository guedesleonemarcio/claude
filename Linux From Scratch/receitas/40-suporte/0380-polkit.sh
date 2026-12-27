# Polkit-127
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/polkit.html
FONTES=(polkit-127.tar.gz)

construir() {
groupadd -fg 27 polkitd
id -u polkitd &>/dev/null ||
useradd -c "PolicyKit Daemon Owner" -d /etc/polkit-1 -u 27 \
        -g polkitd -s /bin/false polkitd

mkdir -p build
cd    build

meson setup ..                   \
      --prefix=/usr              \
      --buildtype=release        \
      -D man=false               \
      -D os_type=lfs             \
      -D session_tracking=logind \
      -D tests=false

ninja

ninja install
}
