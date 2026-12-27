# Meson-1.12.0
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/meson.html
FONTES=(meson-1.12.0.tar.gz)

construir() {
pip3 wheel -w dist --no-cache-dir --no-build-isolation --no-deps $PWD

pip3 install --no-index --find-links dist meson
install -vDm644 data/shell-completions/bash/meson /usr/share/bash-completion/completions/meson
install -vDm644 data/shell-completions/zsh/_meson /usr/share/zsh/site-functions/_meson
}
