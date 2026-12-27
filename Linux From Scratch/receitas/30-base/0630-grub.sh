# GRUB-2.14
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/grub.html
FONTES=(grub-2.14.tar.xz)

construir() {
unset {C,CPP,CXX,LD}FLAGS
sed 's/--image-base/--nonexist-linker-option/' -i configure

# BIOS
./configure --prefix=/usr --sysconfdir=/etc --disable-efiemu --disable-werror
make
make install
make clean

# UEFI de 64 bits
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --target=x86_64     \
            --with-platform=efi \
            --disable-efiemu    \
            --disable-werror
make
make install
}
