# Inetutils-2.8
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/inetutils.html
FONTES=(inetutils-2.8.tar.gz)

construir() {
sed -i 's/def HAVE_TERMCAP_TGETENT/ 1/' telnet/telnet.c

./configure --prefix=/usr        \
            --bindir=/usr/bin    \
            --localstatedir=/var \
            --disable-logger     \
            --disable-whois      \
            --disable-rcp        \
            --disable-rexec      \
            --disable-rlogin     \
            --disable-rsh        \
            --disable-servers

make

make install

mv -v /usr/{,s}bin/ifconfig
}
