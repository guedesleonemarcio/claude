# MarkupSafe-3.0.3
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/markupsafe.html
FONTES=(markupsafe-3.0.3.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

pip3 install --no-index --find-links dist Markupsafe
}
