# Cython
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html
FONTES=(cython-3.2.9.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD
pip3 install --no-index --find-links dist --no-user Cython
}
