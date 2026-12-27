# Python-3.14.7
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/Python.html
FONTES=(Python-3.14.7.tar.xz Python-3.14.7-openssl_4-1.patch)

construir() {
patch -Np1 -i ../Python-3.14.7-openssl_4-1.patch

./configure --prefix=/usr          \
            --enable-shared        \
            --with-system-expat    \
            --without-static-libpython

make

make install

cat > /etc/pip.conf << EOF
[global]
root-user-action = ignore
disable-pip-version-check = true
EOF
}
