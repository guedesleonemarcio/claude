# Libstdc++ from GCC-16.2.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter05/gcc-libstdc++.html
FONTES=(gcc-16.2.0.tar.xz)

construir() {
mkdir -pv build
cd       build

../libstdc++-v3/configure      \
    --host=$LFS_TGT            \
    --build=$(../config.guess) \
    CXX=$LFS_TGT-gcc           \
    --prefix=/usr              \
    --disable-multilib         \
    --disable-nls              \
    --disable-libstdcxx-pch    \
    --with-gxx-include-dir=/tools/$LFS_TGT/include/c++/16.2.0

make

make DESTDIR=$LFS install

rm -fv $LFS/usr/lib/lib{stdc++{,exp,fs},supc++}.la
}
