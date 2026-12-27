# Diffutils-3.12
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/diffutils.html
FONTES=(diffutils-3.12.tar.xz)

construir() {
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            gl_cv_func_strcasecmp_works=yes \
            --build=$(./build-aux/config.guess)

make

make DESTDIR=$LFS install
}
