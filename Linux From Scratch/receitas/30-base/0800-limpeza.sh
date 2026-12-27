# Cleaning Up
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/cleanup.html
FONTES=()

construir() {
find /tmp -mindepth 1 -delete || true
find /usr/lib /usr/libexec -name \*.la -delete
find /usr -depth -name "$(uname -m)-lfs-linux-gnu*" -exec rm -rf {} +
if id tester &>/dev/null; then userdel -r tester || true; fi
}
