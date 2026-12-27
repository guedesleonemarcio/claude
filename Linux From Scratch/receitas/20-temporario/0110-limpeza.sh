# Cleaning up and Saving the Temporary System
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter07/cleanup.html
FONTES=()

construir() {
rm -rf /usr/share/{info,man,doc}/*
find /usr/{lib,libexec} -name \*.la -delete
rm -rf /tools
}
