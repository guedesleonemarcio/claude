# which
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/which.html
FONTES=()

construir() {
cat > /usr/bin/which << "EOF"
#!/bin/bash
type -pa "$@" | head -n 1 ; exit ${PIPESTATUS[0]}
EOF
chmod -v 755 /usr/bin/which
}
