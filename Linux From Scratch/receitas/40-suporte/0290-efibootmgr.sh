# efibootmgr-18
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/efibootmgr.html
FONTES=(efibootmgr-18.tar.gz)

construir() {
make EFIDIR=LFS EFI_LOADER=grubx64.efi

make install EFIDIR=LFS
}
