# NSPR-4.40
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/nspr.html
FONTES=(nspr-4.40.tar.gz)

construir() {
cd nspr

sed -i '/^RELEASE/s|^|#|' pr/src/misc/Makefile.in
sed -i 's|$(LIBRARY) ||'  config/rules.mk

./configure --prefix=/usr   \
            --with-mozilla  \
            --with-pthreads \
            $([ $(uname -m) = x86_64 ] && echo --enable-64bit)
make

make install
}
