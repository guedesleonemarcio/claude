# M4-1.4.21
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter06/m4.html
FONTES=(m4-1.4.21.tar.xz)

construir() {
cat > $LFS/usr/share/config.site << EOF
ac_cv_func_posix_spawn_file_actions_addchdir=yes
ac_cv_func_posix_spawn_file_actions_addfchdir=yes
EOF

./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)

make

make DESTDIR=$LFS install
}
