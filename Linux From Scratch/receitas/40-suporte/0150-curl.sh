# cURL-8.21.0
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/curl.html
FONTES=(curl-8.21.0.tar.xz)

construir() {
./configure --prefix=/usr    \
            --disable-static \
            --with-openssl   \
            --with-ca-path=/etc/ssl/certs
make

make install
}
