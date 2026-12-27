# NetworkManager-1.58.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/networkmanager.html
FONTES=(NetworkManager-1.58.1.tar.xz)

construir() {
{ grep -rl '^#!.*python$' . || true; } | xargs -r sed -i '1s/python/&3/'

mkdir -p build
cd    build

meson setup ..                    \
      --prefix=/usr               \
      --buildtype=release         \
      -D libaudit=no              \
      -D nmtui=true               \
      -D ovs=false                \
      -D ppp=false                \
      -D nbft=false               \
      -D selinux=false            \
      -D qt=false                 \
      -D session_tracking=systemd \
      -D nm_cloud_setup=false     \
      -D clat=false               \
      -D modem_manager=false       \
      -D introspection=false       \
      -D vapi=false                \
      -D docs=false                \
      -D tests=no
ninja

ninja install

for file in $(echo ../man/*.[1578]); do
    section=${file##*.}
    install -vdm 755 /usr/share/man/man$section
    install -vm 644 $file /usr/share/man/man$section/
done

cat > /etc/NetworkManager/NetworkManager.conf << "EOF"
[main]
plugins=keyfile
EOF

cat > /etc/NetworkManager/conf.d/polkit.conf << "EOF"
[main]
auth-polkit=true
EOF

groupadd -fg 86 netdev
cat > /usr/share/polkit-1/rules.d/org.freedesktop.NetworkManager.rules << "EOF"
polkit.addRule(function(action, subject) {
    if (action.id.indexOf("org.freedesktop.NetworkManager.") == 0 && subject.isInGroup("netdev")) {
        return polkit.Result.YES;
    }
});
EOF
}
