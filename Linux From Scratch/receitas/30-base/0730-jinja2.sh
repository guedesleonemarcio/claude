# Jinja2-3.1.6
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/jinja2.html
FONTES=(jinja2-3.1.6.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

pip3 install --no-index --find-links dist Jinja2
}
