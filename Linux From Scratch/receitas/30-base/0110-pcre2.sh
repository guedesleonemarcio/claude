# Pcre2-10.47
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/pcre2.html
FONTES=(pcre2-10.47.tar.bz2)

construir() {
./configure --prefix=/usr                       \
            --docdir=/usr/share/doc/pcre2-10.47 \
            --enable-unicode                    \
            --enable-jit                        \
            --enable-pcre2-16                   \
            --enable-pcre2-32                   \
            --enable-pcre2grep-libz             \
            --enable-pcre2grep-libbz2           \
            --enable-pcre2test-libreadline      \
            --disable-static

make

make install
}
