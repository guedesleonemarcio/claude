# Glibc-2.44
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter05/glibc.html
FONTES=(glibc-2.44.tar.xz glibc-fhs-1.patch glibc-2.44-upstream_fixes-1.patch)

construir() {
case $(uname -m) in
    i?86)   ln -sfv ld-linux.so.2 $LFS/lib/ld-lsb.so.3
    ;;
    x86_64) ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64
            ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64/ld-lsb-x86-64.so.3
    ;;
esac

patch -Np1 -i ../glibc-fhs-1.patch

patch -Np1 -i ../glibc-2.44-upstream_fixes-1.patch

mkdir -pv build
cd       build

echo "rootsbindir=/usr/sbin" > configparms

../configure                             \
      --prefix=/usr                      \
      --host=$LFS_TGT                    \
      --build=$(../scripts/config.guess) \
      --disable-nscd                     \
      libc_cv_slibdir=/usr/lib           \
      --enable-kernel=5.10

make

make DESTDIR=$LFS install

sed '/RTLDLIST=/s@/usr@@g' -i $LFS/usr/bin/ldd

# Confere a cadeia de ferramentas antes de seguir (seção 5.5 do livro).
echo 'int main(){}' | $LFS_TGT-gcc -x c - -v -Wl,--verbose &> dummy.log
$LFS_TGT-readelf -l a.out > dummy.elf
grep -q 'ld-linux-x86-64.so.2' dummy.elf || erro "interpretador incorreto"
grep -E -q "$LFS/lib.*/S?crt1.o succeeded" dummy.log || erro "crt1.o fora de $LFS"
grep -q "^ $LFS/usr/include" dummy.log || erro "cabeçalhos fora de $LFS"
grep -q "/lib.*/libc.so.6 succeeded" dummy.log || erro "libc.so.6 não encontrada"
rm -f a.out dummy.log dummy.elf
}
