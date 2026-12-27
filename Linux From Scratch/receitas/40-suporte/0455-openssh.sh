# openssh-10.6p2 (cliente e servidor)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/openssh.html
# O livro traz a 10.5p1; esta é mais nova por causa das correções de segurança.
# A configuração e o serviço ficam em 80-sistema/0030-servicos.sh.
FONTES=(openssh-10.6p2.tar.gz)

construir() {
install -v -g sys -m700 -d /var/lib/sshd
groupadd -fg 50 sshd
if ! id sshd &> /dev/null; then
    useradd -c 'sshd PrivSep' -d /var/lib/sshd -g sshd -s /bin/false -u 50 sshd
fi

./configure --prefix=/usr                            \
            --sysconfdir=/etc/ssh                    \
            --with-privsep-path=/var/lib/sshd        \
            --with-default-path=/usr/bin             \
            --with-superuser-path=/usr/sbin:/usr/bin \
            --with-pid-dir=/run                      \
            --with-pam
make

# "install" criaria chaves do servidor aqui, e toda máquina instalada pela ISO
# teria a mesma identidade. Cada uma gera as suas quando o serviço inicia.
make install-nokeys
rm -f /etc/ssh/ssh_host_*
install -v -m755 contrib/ssh-copy-id   /usr/bin
install -v -m644 contrib/ssh-copy-id.1 /usr/share/man/man1

sed 's@d/login@d/sshd@g' /etc/pam.d/login > /etc/pam.d/sshd
chmod 644 /etc/pam.d/sshd
}
