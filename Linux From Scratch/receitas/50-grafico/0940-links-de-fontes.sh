# links-de-fontes
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html
FONTES=()

construir() {
install -v -d -m755 /usr/share/fonts
ln -svfn /usr/share/fonts/X11/OTF /usr/share/fonts/X11-OTF
ln -svfn /usr/share/fonts/X11/TTF /usr/share/fonts/X11-TTF
}
