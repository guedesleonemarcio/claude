# Wheel-0.48.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/wheel.html
FONTES=(wheel-0.48.0.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

pip3 install --no-index --find-links dist wheel
}
