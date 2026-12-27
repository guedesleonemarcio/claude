# make-ca-1.16.1
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/make-ca.html
FONTES=(make-ca-1.16.1.tar.gz nss-3.126.tar.gz)

construir() {
sed '/mktemp/s/-t //' -i make-ca

make install
install -vdm755 /etc/ssl/local

systemctl enable update-pki.timer

# Usa a lista da Mozilla que vem no NSS (já verificada por hash); a rede é só reserva.
tar -xf ../nss-3.126.tar.gz nss-3.126/nss/lib/ckfw/builtins/certdata.txt
/usr/sbin/make-ca -f -C "$PWD/nss-3.126/nss/lib/ckfw/builtins/certdata.txt" || /usr/sbin/make-ca -g -f
[[ -s /etc/pki/tls/certs/ca-bundle.crt ]] || erro "certificados não gerados"
}
