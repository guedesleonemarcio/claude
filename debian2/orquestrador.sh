#!/bin/bash
# Orquestrador do Debian 13 OPC: roda dentro de uma VM Debian 13 no VirtualBox
# e executa, em ordem, tudo o que é preciso para gerar a ISO.
#
#   bash orquestrador.sh             executa as etapas que faltam
#   bash orquestrador.sh --lista     mostra o andamento
#   bash orquestrador.sh --de iso    refaz a partir de uma etapa
#   bash orquestrador.sh --limpar    apaga a pasta de trabalho
set -Eeuo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=config.sh
. "$AQUI/config.sh"

ETAPAS=(ferramentas additions iso entrega conferencia)
declare -A DESCRICAO=(
    [ferramentas]="Instalar as ferramentas de construção na VM"
    [additions]="Baixar e verificar o Guest Additions $VBOX_VERSAO"
    [iso]="Construir o sistema e a ISO (etapa demorada)"
    [entrega]="Copiar a ISO para a pasta saida"
    [conferencia]="Conferir o conteúdo da ISO"
)
MARCAS="$TRABALHO/etapas"
REGISTRO="$TRABALHO/construcao.log"
GA_ISO="$TRABALHO/VBoxGuestAdditions_$VBOX_VERSAO.iso"
ETAPA_ATUAL=""

info()  { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
aviso() { printf '\033[1;33mAVISO: %s\033[0m\n' "$*"; }
erro()  { printf '\n\033[1;31mERRO: %s\033[0m\n' "$*" >&2; exit 1; }
uso()   { sed -n '5,8s/^# *//p' "${BASH_SOURCE[0]}"; }

ao_falhar() {
    printf '\n\033[1;31mFalhou%s (linha %s).\033[0m\n' "${ETAPA_ATUAL:+ na etapa \"$ETAPA_ATUAL\"}" "$1" >&2
    printf 'Registro: %s\nPara continuar de onde parou, rode o orquestrador de novo.\n' "$REGISTRO" >&2
}

existe_etapa() {
    local e
    for e in "${ETAPAS[@]}"; do [[ $e == "$1" ]] && return 0; done
    return 1
}

# Apaga a marca da etapa indicada e de todas as seguintes.
refazer_de() {
    local e achou=0
    for e in "${ETAPAS[@]}"; do
        if [[ $e == "$1" ]]; then achou=1; fi
        if (( achou )); then rm -f "$MARCAS/$e"; fi
    done
}

listar() {
    local e s
    for e in "${ETAPAS[@]}"; do
        s="pendente"
        if [[ -e $MARCAS/$e ]]; then s="feita"; fi
        printf '  %-12s %-9s %s\n' "$e" "$s" "${DESCRICAO[$e]}"
    done
}

# Resumo de tudo o que influencia a ISO; se mudar, ela é reconstruída.
impressao_digital() {
    (cd "$AQUI" && find config.sh orquestrador.sh sistema -type f -print0 |
        LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -d' ' -f1)
}

verificar_vm() {
    [[ $(dpkg --print-architecture 2>/dev/null) == amd64 ]] || erro "é preciso um Debian de 64 bits (amd64)."
    local ID="" VERSION_ID="" PRETTY_NAME=""
    # shellcheck disable=SC1091
    . /etc/os-release
    [[ $ID == debian && $VERSION_ID == 13 ]] ||
        erro "a VM precisa ter o Debian 13 (esta tem: ${PRETTY_NAME:-desconhecido})."

    local virt ram livre
    virt=$(systemd-detect-virt 2>/dev/null || true)
    [[ $virt == oracle ]] || aviso "esta máquina não parece ser uma VM do VirtualBox (detectado: ${virt:-nada})."

    case "$(stat -f -c %T "$TRABALHO")" in
        vboxsf|fuseblk|nfs|smb2|cifs|v9fs|tmpfs) erro "$TRABALHO precisa estar no disco da VM." ;;
    esac
    ram=$(awk '/^MemTotal:/ {print int($2 / 1048576 + 0.5)}' /proc/meminfo)
    livre=$(df -BG --output=avail "$TRABALHO" | tail -1 | tr -dc 0-9)
    printf 'VM: %s núcleos, %s GB de RAM, %s GB livres em disco\n' "$(nproc)" "$ram" "$livre"
    (( ram >= 4 )) || aviso "pouca memória; o recomendado são 8 GB."
    if [[ ! -e $MARCAS/iso ]] && (( livre < ESPACO_MINIMO_GB )); then
        erro "são precisos ${ESPACO_MINIMO_GB} GB livres no disco da VM."
    fi
}

# =============================== ETAPAS =======================================

etapa_ferramentas() {
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y --no-install-recommends live-build debootstrap squashfs-tools xorriso \
        mtools dosfstools apt-utils cpio xz-utils bzip2 file wget rsync ca-certificates \
        debian-archive-keyring librsvg2-bin
}

etapa_additions() {
    if ! sha256sum --status -c <<<"$VBOX_SHA256  $GA_ISO" 2>/dev/null; then
        wget -nv -O "$GA_ISO" "https://download.virtualbox.org/virtualbox/$VBOX_VERSAO/VBoxGuestAdditions_$VBOX_VERSAO.iso"
    fi
    sha256sum -c <<<"$VBOX_SHA256  $GA_ISO" ||
        erro "SHA256 não confere. Se mudou VBOX_VERSAO, atualize também VBOX_SHA256 em config.sh."
}

etapa_iso() {
    local digital raiz tmp h
    digital=$(impressao_digital)
    mkdir -p "$TRABALHO/lb" "$TRABALHO/mnt"
    cd "$TRABALHO/lb"

    lb clean                               # mantém o cache de pacotes
    rm -rf config auto local
    rm -f ./*.iso
    lb config \
        --mode debian \
        --distribution trixie \
        --architecture amd64 \
        --linux-flavours amd64 \
        --linux-packages "linux-image linux-headers" \
        --archive-areas "main contrib non-free non-free-firmware" \
        --mirror-bootstrap "$ESPELHO" \
        --mirror-binary "$ESPELHO" \
        --mirror-chroot-security "$ESPELHO_SEGURANCA" \
        --mirror-binary-security "$ESPELHO_SEGURANCA" \
        --security true --updates true \
        --apt-recommends true \
        --firmware-chroot false --firmware-binary false \
        --debian-installer none \
        --memtest none \
        --binary-images iso-hybrid \
        --bootloaders "grub-pc,grub-efi" \
        --chroot-squashfs-compression-type zstd \
        --iso-volume "$ISO_ROTULO" \
        --iso-application "Debian 13 OPC" \
        --bootappend-live "boot=live components quiet noautologin username=$USUARIO hostname=$NOME_MAQUINA locales=$IDIOMA timezone=$FUSO keyboard-layouts=$TECLADO_LAYOUT keyboard-model=$TECLADO_MODELO" \
        --bootappend-live-failsafe none

    cp "$AQUI"/sistema/pacotes/*.list.* config/package-lists/
    mkdir -p config/bootloaders/grub-pc
    cp "$AQUI"/sistema/grub/*.cfg config/bootloaders/grub-pc/

    # Sem herdar dono e permissões: a pasta compartilhada do VirtualBox os distorce.
    raiz=config/includes.chroot_after_packages
    mkdir -p "$raiz"
    cp -r --no-preserve=mode,ownership "$AQUI"/sistema/arquivos/. "$raiz/"
    find "$raiz" -type d -exec chmod 755 {} +
    find "$raiz" -type f -exec chmod 644 {} +
    chmod 755 "$raiz"/usr/local/bin/* "$raiz"/usr/local/sbin/* "$raiz"/etc/grub.d/*
    chmod 440 "$raiz"/etc/sudoers.d/*

    # Material usado só pelos ganchos; o último deles apaga esta pasta.
    tmp="$raiz/opc-build"
    mkdir -p "$tmp"
    cp "$AQUI/config.sh" "$tmp/config.sh"
    mount -o loop,ro "$GA_ISO" "$TRABALHO/mnt"
    cp "$TRABALHO/mnt/VBoxLinuxAdditions.run" "$tmp/" ||
        { umount "$TRABALHO/mnt"; erro "instalador do Guest Additions não encontrado."; }
    umount "$TRABALHO/mnt"

    for h in "$AQUI"/sistema/hooks/*.hook.chroot; do
        install -m 755 "$h" "config/hooks/normal/$(basename "$h")"
    done

    # Arquivos editados no Windows podem vir com CRLF, que quebra os scripts.
    find "$raiz" config/hooks/normal config/package-lists config/bootloaders -type f \
        ! -name '*.run' -exec sed -i 's/\r$//' {} +

    lb build
    compgen -G './*.iso' >/dev/null || erro "o live-build terminou sem gerar a ISO."
    echo "$digital" > "$TRABALHO/digital"
}

etapa_entrega() {
    mkdir -p "$AQUI/saida"
    cp "$TRABALHO"/lb/*.iso "$AQUI/saida/$ISO_NOME"
    (cd "$AQUI/saida" && sha256sum "$ISO_NOME" > "$ISO_NOME.sha256")
}

# Confere se cada requisito está mesmo dentro da ISO.
etapa_conferencia() {
    local lista="$TRABALHO/conteudo.txt" boot="$TRABALHO/boot.txt" falhas=0
    # Extrai o sistema da própria ISO entregue, para conferir o produto final.
    local sfs="$TRABALHO/conferir.squashfs"
    rm -f "$sfs"
    xorriso -osirrox on -indev "$AQUI/saida/$ISO_NOME" -extract /live/filesystem.squashfs "$sfs"
    unsquashfs -ll "$sfs" > "$lista"
    rm -f "$TRABALHO/grub.txt"
    xorriso -osirrox on -indev "$AQUI/saida/$ISO_NOME" -extract /boot/grub/grub.cfg "$TRABALHO/grub.txt"
    rm -f "$sfs"
    xorriso -indev "$AQUI/saida/$ISO_NOME" -report_el_torito plain > "$boot" 2>&1

    conferir() {   # descrição, expressão, arquivo
        if grep -qE -- "$2" "$3"; then
            printf '  [ok]    %s\n' "$1"
        else
            printf '  [FALTA] %s\n' "$1"
            falhas=$((falhas + 1))
        fi
    }
    conferir "Boot por BIOS"                    'boot img.* BIOS '                       "$boot"
    conferir "Boot por UEFI"                    'boot img.* UEFI '                       "$boot"
    conferir "Início em modo texto"             'system/default\.target -> .*multi-user' "$lista"
    conferir "Login com senha na ISO"           'noautologin'                           "$TRABALHO/grub.txt"
    conferir "Tela de login gráfica"            '/usr/sbin/lightdm-gtk-greeter$'         "$lista"
    conferir "Usuário $USUARIO"                 "/home/$USUARIO\$"                       "$lista"
    conferir "XFCE"                             '/usr/bin/startxfce4$'                   "$lista"
    conferir "Calamares"                        '/usr/bin/calamares$'                    "$lista"
    conferir "Guest Additions: vboxguest"       '/misc/vboxguest\.ko'                    "$lista"
    conferir "Guest Additions: vboxsf (pastas)" '/misc/vboxsf\.ko'                       "$lista"
    conferir "RX 580: driver amdgpu"            '/amdgpu\.ko'                            "$lista"
    conferir "RX 580: firmware polaris10"       '/amdgpu/polaris10_'                     "$lista"
    conferir "RX 580: Vulkan (RADV)"            '/libvulkan_radeon\.so'                  "$lista"
    conferir "RX 580: comando de verificação"   '/verificar-rx580$'                      "$lista"
    conferir "Wi-Fi: NetworkManager"            '/usr/sbin/NetworkManager$'              "$lista"
    conferir "Wi-Fi: firmware Realtek"          '/firmware/rtlwifi/'                     "$lista"
    conferir "Wi-Fi: firmware Intel"            '/iwlwifi-.*\.ucode'                     "$lista"
    conferir "Servidor SSH"                     '/usr/sbin/sshd$'                       "$lista"
    conferir "SSH inicia com o sistema"         'multi-user\.target\.wants/ssh\.service'  "$lista"
    conferir "SSH: criação das chaves"          'wants/opc-ssh-chaves\.service'          "$lista"
    conferir "Mouse em modo texto (gpm)"        '/usr/sbin/gpm$'                         "$lista"
    (( falhas == 0 )) || erro "$falhas item(ns) não encontrado(s). A ISO está em saida/, mas revise antes de usar."
}

# ============================= EXECUÇÃO =======================================

executar_etapas() {
    local e n=0 inicio
    if [[ -e $MARCAS/iso && $(cat "$TRABALHO/digital" 2>/dev/null) != "$(impressao_digital)" ]]; then
        aviso "os scripts mudaram desde a última ISO; ela será reconstruída."
        refazer_de additions
    fi
    [[ -s $AQUI/saida/$ISO_NOME ]] || refazer_de entrega
    for e in "${ETAPAS[@]}"; do
        n=$((n + 1))
        if [[ -e $MARCAS/$e ]]; then
            info "[$n/${#ETAPAS[@]}] ${DESCRICAO[$e]}: já feita"
            continue
        fi
        info "[$n/${#ETAPAS[@]}] ${DESCRICAO[$e]}"
        ETAPA_ATUAL=$e
        inicio=$SECONDS
        # Chamada direta: dentro de "if" ou "||" o bash ignoraria as falhas.
        "etapa_$e"
        touch "$MARCAS/$e"
        printf 'Concluída em %d min %d s\n' $(((SECONDS - inicio) / 60)) $(((SECONDS - inicio) % 60))
    done
    ETAPA_ATUAL=""
}

principal() {
    local acao=construir de=""
    case "${1:-}" in
        "") ;;
        --lista) acao=lista ;;
        --limpar) acao=limpar ;;
        --de) de="${2:-}"
              existe_etapa "$de" || erro "use --de com uma destas etapas: ${ETAPAS[*]}" ;;
        -h|--help|--ajuda) uso; exit 0 ;;
        *) uso; erro "opção desconhecida: $1" ;;
    esac

    if [[ $acao == lista ]]; then listar; exit 0; fi

    # Torna-se root sozinho: com sudo, se o usuário puder; senão, com su.
    if [[ $EUID -ne 0 ]]; then
        local eu="$AQUI/orquestrador.sh"
        if command -v sudo >/dev/null && id -nG | grep -qw sudo; then
            exec sudo env TRABALHO="$TRABALHO" bash "$eu" "$@"
        fi
        echo "Digite a senha do root da VM:"
        exec su - root -c "$(printf '%q ' env TRABALHO="$TRABALHO" bash "$eu" "$@")"
    fi

    [[ $TRABALHO == /*/* ]] || erro "TRABALHO inválido: $TRABALHO"
    mkdir -p "$MARCAS"
    exec 9>"$TRABALHO/trava"
    flock -n 9 || erro "o orquestrador já está rodando em outro terminal."

    if [[ $acao == limpar ]]; then
        ! grep -q " $TRABALHO/" /proc/mounts || erro "há montagens ativas em $TRABALHO; reinicie a VM e repita."
        rm -rf --one-file-system "$TRABALHO"
        info "Pasta de trabalho apagada. A pasta saida foi mantida."
        exit 0
    fi

    trap 'ao_falhar "$LINENO"' ERR
    # 9>&-: o tee não pode herdar a trava
    exec > >(tee -a "$REGISTRO" 9>&-) 2>&1
    printf '\n######## %s ########\n' "$(date '+%d/%m/%Y %H:%M:%S')"

    verificar_vm
    if [[ -n $de ]]; then refazer_de "$de"; fi
    executar_etapas

    info "Pronto: $AQUI/saida/$ISO_NOME ($(du -h "$AQUI/saida/$ISO_NOME" | cut -f1))"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    principal "$@"
fi
