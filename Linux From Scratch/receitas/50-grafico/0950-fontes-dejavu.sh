# fontes-dejavu
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/TTF-and-OTF-fonts.html
FONTES=(dejavu-fonts-ttf-2.37.tar.bz2)

construir() {
install -v -d -m755 /usr/share/fonts/dejavu
install -v -m644 ttf/*.ttf /usr/share/fonts/dejavu
fc-cache /usr/share/fonts/dejavu
}
