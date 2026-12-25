# shellcheck shell=bash disable=SC2034
# Opções do sistema. Depois de mudar algo aqui, rode: bash orquestrador.sh

# --- Usuário e máquina ---
USUARIO="opc"
SENHA="opc123"
NOME_MAQUINA="debian-opc"

# --- Região ---
IDIOMA="pt_BR.UTF-8"
FUSO="America/Sao_Paulo"
TECLADO_LAYOUT="br"
TECLADO_MODELO="abnt2"

# --- VirtualBox Guest Additions (use a versão do VirtualBox do Windows) ---
VBOX_VERSAO="7.2.22"
# SHA256 publicado em https://download.virtualbox.org/virtualbox/<versao>/SHA256SUMS
VBOX_SHA256="fc41354d8b974051fa33ca5a4f9c999a58c6e0dfc595b02a924a544392234b3d"

# --- Construção ---
ESPELHO="http://deb.debian.org/debian/"
ESPELHO_SEGURANCA="http://security.debian.org/debian-security/"
ISO_NOME="debian13-opc-amd64.iso"
ISO_ROTULO="DEBIAN13_OPC"
# Precisa ficar no disco da VM (ext4), nunca em pasta compartilhada.
TRABALHO="${TRABALHO:-/var/tmp/debian13-opc}"
ESPACO_MINIMO_GB=20
