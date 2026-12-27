# lxde-icon-theme-0.5.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/lxde-icon-theme.html
FONTES=(lxde-icon-theme-0.5.1.tar.xz)

construir() {
./configure --prefix=/usr

make install

gtk-update-icon-cache -qf /usr/share/icons/nuoveXT2
}
