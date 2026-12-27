# slang-2.3.3
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/slang.html
FONTES=(slang-2.3.3.tar.bz2)

construir() {
./configure --prefix=/usr       \
            --sysconfdir=/etc   \
            --with-readline=gnu
make -j1 RPATH=

make install_doc_dir=/usr/share/doc/slang-2.3.3   \
     SLSH_DOC_DIR=/usr/share/doc/slang-2.3.3/slsh \
     RPATH= install
}
