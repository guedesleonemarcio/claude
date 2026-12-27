# GCC-16.2.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/gcc.html
FONTES=(gcc-16.2.0.tar.xz)
PESADO=1

construir() {
case $(uname -m) in
  x86_64)
    sed -e '/m64=/s/lib64/lib/' \
        -i.orig gcc/config/i386/t-linux64
  ;;
esac

mkdir -pv build
cd       build

../configure --prefix=/usr            \
             LD=ld                    \
             --enable-languages=c,c++ \
             --enable-default-pie     \
             --enable-default-ssp     \
             --enable-host-pie        \
             --enable-targets=all     \
             --disable-multilib       \
             --disable-bootstrap      \
             --disable-fixincludes    \
             --with-system-zlib \
             CFLAGS="-O2 -pipe" CXXFLAGS="-O2 -pipe" \
             CFLAGS_FOR_TARGET=-O2 CXXFLAGS_FOR_TARGET=-O2

make

make install

chown -v -R root:root $(gcc -print-file-name=include){,-fixed}

ln -sfvr /usr/bin/cpp /usr/lib

ln -sfv gcc.1 /usr/share/man/man1/cc.1

ln -sfvr $(gcc -print-prog-name=liblto_plugin.so) /usr/lib/bfd-plugins/

mkdir -pv /usr/share/gdb/auto-load/usr/lib
mv -v /usr/lib/*gdb.py /usr/share/gdb/auto-load/usr/lib

# Confere o compilador definitivo (seção 8.32 do livro).
echo 'int main(){}' | cc -x c - -v -Wl,--verbose &> dummy.log
readelf -l a.out > dummy.elf
grep -q 'ld-linux-x86-64.so.2' dummy.elf || erro "interpretador incorreto"
grep -E -q '/usr/lib.*/S?crt1.o succeeded' dummy.log || erro "crt1.o não encontrado"
grep -q '^ /usr/include' dummy.log || erro "cabeçalhos fora de /usr/include"
grep -q '/lib.*/libc.so.6 succeeded' dummy.log || erro "libc.so.6 não encontrada"
rm -f a.out dummy.log dummy.elf
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
ulimit -s -H unlimited || true
chown -R tester .
su tester -c "PATH=$PATH make -k check"
}
