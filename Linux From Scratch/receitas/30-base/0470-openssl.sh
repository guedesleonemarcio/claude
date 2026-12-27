# OpenSSL-4.0.1
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/openssl.html
FONTES=(openssl-4.0.1.tar.gz)

construir() {
./config --prefix=/usr         \
         --openssldir=/etc/ssl \
         --libdir=lib          \
         shared                \
         zlib-dynamic

make

make INSTALL_LIBS= MANSUFFIX=ssl install
}
