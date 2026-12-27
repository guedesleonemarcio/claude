# Flit-Core-4.0.2
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/flit-core.html
FONTES=(flit_core-4.0.2.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

pip3 install --no-index --find-links dist flit_core
}
