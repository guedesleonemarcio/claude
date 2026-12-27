# Glibc-2.44
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/glibc.html
FONTES=(glibc-2.44.tar.xz glibc-fhs-1.patch glibc-2.44-upstream_fixes-1.patch tzdata2026c.tar.gz)

construir() {
patch -Np1 -i ../glibc-fhs-1.patch

patch -Np1 -i ../glibc-2.44-upstream_fixes-1.patch

mkdir -pv build
cd       build

../configure --prefix=/usr                   \
             --disable-werror                \
             --disable-nscd                  \
             libc_cv_slibdir=/usr/lib        \
             --enable-stack-protector=strong \
             --enable-kernel=5.10

make

touch /etc/ld.so.conf

sed '/test-installation/s@$(PERL)@echo not running@' -i ../Makefile

make DESTDIR=$PWD/dest install
install -vm755 dest/usr/lib/*.so.* /usr/lib

DIR=$(dirname $(gcc -print-libgcc-file-name))
[ -e $DIR/include/limits.h ]    || mv $DIR/include{-fixed,}/limits.h
[ -e $DIR/include/syslimits.h ] || mv $DIR/include{-fixed,}/syslimits.h
rm -rfv $DIR/include-fixed/*

make install

sed '/RTLDLIST=/s@/usr@@g' -i /usr/bin/ldd

cat > /etc/nsswitch.conf << "EOF"
# Begin /etc/nsswitch.conf

passwd: files systemd
group: files systemd
shadow: files systemd

hosts: mymachines resolve [!UNAVAIL=return] files myhostname dns
networks: files

protocols: files
services: files
ethers: files
rpc: files

# End /etc/nsswitch.conf
EOF

tar -xf ../../tzdata2026c.tar.gz

ZONEINFO=/usr/share/zoneinfo
mkdir -pv $ZONEINFO/{posix,right}

for tz in etcetera southamerica northamerica europe africa antarctica  \
          asia australasia backward; do
    zic -L /dev/null   -d $ZONEINFO       ${tz}
    zic -L /dev/null   -d $ZONEINFO/posix ${tz}
    zic -L leapseconds -d $ZONEINFO/right ${tz}
done

cp -v zone.tab zone1970.tab iso3166.tab $ZONEINFO
zic -d $ZONEINFO -p America/New_York
unset ZONEINFO tz

cat > /etc/ld.so.conf << "EOF"
# Begin /etc/ld.so.conf
/usr/local/lib
/opt/lib

EOF

localedef -i C -f UTF-8 C.UTF-8 || true
localedef -i en_US -f ISO-8859-1 en_US
localedef -i en_US -f UTF-8 en_US.UTF-8
localedef -i pt_BR -f ISO-8859-1 pt_BR
localedef -i pt_BR -f UTF-8 pt_BR.UTF-8
if [[ $IDIOMA == *.UTF-8 ]]; then localedef -i "${IDIOMA%.UTF-8}" -f UTF-8 "$IDIOMA"; fi
[[ -e /usr/share/zoneinfo/$FUSO ]] || erro "fuso desconhecido: $FUSO"
ln -sfv "/usr/share/zoneinfo/$FUSO" /etc/localtime
}

# Só com TESTES="sim" em config.sh; falhas viram aviso.
testar() {
make check
}
