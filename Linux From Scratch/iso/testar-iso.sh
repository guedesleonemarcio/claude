#!/bin/bash
# Testa a ISO no QEMU, de ponta a ponta e sozinho:
#   1. inicia pelo menu do GRUB (BIOS), entra por SSH, confere serviços, rede e som,
#      abre o XFCE com o comando "grafico" e fotografa a tela;
#   2. instala em um disco virtual vazio e inicia o sistema instalado;
#   3. repete o início em UEFI, pela ISO e pelo disco.
# uso: testar-iso.sh [rapido]     rapido = só o passo 1
set -uo pipefail
RAIZ=$(dirname "$(dirname "$(readlink -f "$0")")")
source "$RAIZ/lib/comum.sh"
source <(sed 's/\r$//' "$RAIZ/config.sh")
MODO=${1:-completo}
SAIDA=$RAIZ/saida
ISO=${ISO:-$SAIDA/$ID_DISTRO-$VERSAO_DISTRO-amd64.iso}
AREA=${AREA_TESTE:-$TRABALHO/teste-qemu}
QEMU=${QEMU:-qemu-system-x86_64}
REGISTRO=$SAIDA/teste-qemu.log
PORTA_SSH=$((20000 + RANDOM % 20000)) PORTA_MON=$((PORTA_SSH + 1))
CONTA=teste SENHA_CONTA=Teste-9182
PID='' ruins=0 bons=0

[[ -s $ISO ]] || erro "ISO não encontrada: $ISO"
if ! command -v "$QEMU" > /dev/null || ! command -v ssh > /dev/null; then
    info "Instalando o QEMU..."
    apt-get install -y --no-install-recommends qemu-system-x86 ovmf openssh-client > /dev/null || erro "não consegui instalar o QEMU"
fi
rm -rf "${AREA:?}"      # sobras de um teste interrompido, como um disco pela metade
mkdir -p "$SAIDA" "$AREA"
: > "$REGISTRO"
diga() { echo "$*" | tee -a "$REGISTRO"; }
limpar() { desligar; rm -rf "${AREA:?}"; }
trap limpar EXIT
trap 'exit 130' INT TERM HUP

# --- velocidade -----------------------------------------------------------------
if [[ -n ${ACELERADOR:-} ]]; then read -ra acel <<< "$ACELERADOR"; FATOR=${FATOR:-8}
elif no_virtualbox; then
    acel=(-accel "tcg,thread=multi" -cpu max) FATOR=8 NUCLEOS_TESTE=${NUCLEOS_TESTE:-8}
    diga "VM do VirtualBox: teste sem o VT-x aninhado, que pode travar a VM. É mais lento; a ISO já está pronta."
elif [[ -w /dev/kvm ]]; then acel=(-accel kvm -cpu host); FATOR=1
else
    acel=(-accel "tcg,thread=multi" -cpu max) FATOR=8
    diga "AVISO: sem /dev/kvm o teste fica até 10 vezes mais lento."
fi

# --- a máquina virtual -----------------------------------------------------------
monitor() {   # monitor COMANDO...: comandos para o QEMU
    local c lixo
    { exec 5<> "/dev/tcp/127.0.0.1/$PORTA_MON"; } 2>/dev/null || return 1
    read -r -t 2 lixo <&5 || true
    for c; do printf '%s\n' "$c" >&5; sleep 0.1; done
    sleep 0.3
    exec 5>&-
}

ligar() {   # ligar bios|uefi iso|disco|instalar
    local args=("${acel[@]}" -name teste-opc -smp "${NUCLEOS_TESTE:-4}" -m "${MEMORIA_TESTE:-4096}" -display none -vga virtio
        -monitor "tcp:127.0.0.1:$PORTA_MON,server=on,wait=off"
        -netdev "user,id=rede,hostfwd=tcp:127.0.0.1:$PORTA_SSH-:22" -device e1000,netdev=rede
        -device ich9-ahci,id=sata)
    if [[ $1 == uefi ]]; then
        cp "$OVMF_VARS" "$AREA/vars.fd"
        args+=(-drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE" -drive "if=pflash,format=raw,file=$AREA/vars.fd")
    fi
    if [[ $2 != iso ]]; then
        args+=(-drive "id=d,if=none,format=raw,cache=unsafe,file=$AREA/disco.img" -device "ide-hd,drive=d,bus=sata.0,bootindex=$([[ $2 == disco ]] && echo 0 || echo 1)")
    fi
    if [[ $2 != disco ]]; then
        args+=(-drive "id=c,if=none,format=raw,readonly=on,file=$ISO" -device "ide-cd,drive=c,bus=sata.1,bootindex=0")
    fi
    "$QEMU" "${args[@]}" > "$AREA/qemu.log" 2>&1 &
    PID=$!
    sleep 2
    kill -0 "$PID" 2>/dev/null || { cat "$AREA/qemu.log"; PID=''; return 1; }
}

desligar() {
    [[ -n $PID ]] || return 0
    kill "$PID" 2>/dev/null
    wait "$PID" 2>/dev/null
    PID=''
}

foto() {   # foto NOME: guarda a tela em saida/teste-NOME.png
    rm -f "$AREA/tela.png"
    monitor "screendump $AREA/tela.png -f png" || return 0
    sleep $((1 + FATOR / 4))
    [[ ! -s $AREA/tela.png ]] || cp "$AREA/tela.png" "$SAIDA/teste-$1.png"
}

digitar() {   # digita no console da máquina, como no teclado
    local i c
    for ((i = 0; i < ${#1}; i++)); do
        c=${1:i:1}
        monitor "sendkey $c"
    done
    monitor "sendkey ret"
}

na_maquina() {   # na_maquina COMANDO: por SSH, com a conta atual
    # A senha vai por SSH_ASKPASS: não aparece na linha de comando nem exige outro programa.
    printf '#!/bin/sh\necho "$SENHA_TESTE"\n' > "$AREA/senha.sh"
    chmod 700 "$AREA/senha.sh"
    SENHA_TESTE=$SENHA_ATUAL SSH_ASKPASS=$AREA/senha.sh SSH_ASKPASS_REQUIRE=force DISPLAY=${DISPLAY:-:0} \
        timeout $((${LIMITE:-60} * FATOR)) ssh -q -p "$PORTA_SSH" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
        -o PubkeyAuthentication=no -o NumberOfPasswordPrompts=1 -o ConnectTimeout=$((5 * FATOR)) "$CONTA_ATUAL@127.0.0.1" "$@" 2>> "$REGISTRO"
}

esperar_inicio() {   # espera o SSH responder
    local inicio=$SECONDS
    while ((SECONDS - inicio < 240 * FATOR)); do
        if [[ $(na_maquina 'echo pronto') == pronto ]]; then diga "         iniciou em $(duracao $((SECONDS - inicio)))"; return 0; fi
        kill -0 "$PID" 2>/dev/null || return 1
        sleep 2
    done
    return 1
}

teste() {   # teste DESCRICAO COMANDO...
    local d=$1 saida
    shift
    if saida=$("$@" 2>&1); then diga "  [ ok ] $d"; bons=$((bons + 1)); return 0; fi
    diga "  [FALHA] $d"
    [[ -z $saida ]] || sed 's/^/          /' <<< "$saida" | tail -n 8 | tee -a "$REGISTRO"
    ruins=$((ruins + 1))
    return 1
}

sem_falhas() {   # espera o systemd terminar e mostra os serviços que falharam
    local f
    na_maquina "timeout $((60 * FATOR)) systemctl is-system-running --wait" > /dev/null
    f=$(na_maquina 'systemctl --failed --no-legend --plain') || return 1
    [[ -z $f ]] || { echo "$f"; return 1; }
}

xfce_abre() {
    local i
    monitor 'sendkey ctrl-alt-f1'
    sleep 2
    digitar grafico
    for ((i = 0; i < 40 * FATOR; i++)); do
        if na_maquina 'pgrep -x Xorg && pgrep -x xfwm4 && pgrep -f xfce4-panel && pgrep -x xfdesktop' > /dev/null; then sleep $((5 * FATOR)); return 0; fi
        sleep 1
    done
    na_maquina 'tail -n 8 ~/.local/state/grafico.log'
    return 1
}

conferir_sistema() {   # comum à ISO e ao sistema instalado
    teste "kernel da distribuição"                      na_maquina 'uname -r | grep -q -- -opc'
    teste "nenhum serviço falhou"                       sem_falhas
    teste "inicia em modo texto"                        na_maquina '[ "$(systemctl get-default)" = multi-user.target ] && ! pgrep -x Xorg'
    teste "NetworkManager recebeu endereço"             na_maquina 'nmcli -t -f STATE general | grep -q "^connected"'
    teste "resolve nomes e acessa HTTPS"                na_maquina 'curl -sI -m 40 https://www.linuxfromscratch.org/ | grep -q "^HTTP"'
    teste "sudo funciona"                               na_maquina "echo '$SENHA_ATUAL' | sudo -S -p '' true"
}

# --- roteiro --------------------------------------------------------------------
if [[ $MODO == completo ]]; then
    for par in "${OVMF_CODE:-}|${OVMF_VARS:-}" \
        "/usr/share/OVMF/OVMF_CODE_4M.fd|/usr/share/OVMF/OVMF_VARS_4M.fd" "/usr/share/OVMF/OVMF_CODE.fd|/usr/share/OVMF/OVMF_VARS.fd"; do
        OVMF_CODE=${par%|*} OVMF_VARS=${par#*|}
        [[ ! -s $OVMF_CODE || ! -s $OVMF_VARS ]] || break
    done
fi
diga "Teste da ISO no QEMU ($(agora)), ${acel[1]}"

diga "1. ISO em modo BIOS"
CONTA_ATUAL=$USUARIO SENHA_ATUAL=$SENHA
if [[ $MODO == completo ]]; then truncate -s 20G "$AREA/disco.img"; DISCO_1=instalar; else DISCO_1=iso; fi
ligar bios "$DISCO_1" || erro "o QEMU não iniciou"
# Fotografa até o menu aparecer: tela preta ou só texto dá um arquivo bem menor.
for ((i = 0; i < 20 * FATOR; i++)); do
    foto 1-menu-grub
    [[ ! -s $SAIDA/teste-1-menu-grub.png || $(stat -c %s "$SAIDA/teste-1-menu-grub.png") -lt 6000 ]] || break
    sleep 1
done
if teste "inicia e aceita SSH" esperar_inicio; then
    conferir_sistema
    if teste "o comando grafico abre o XFCE" xfce_abre; then
        teste "PipeWire no ar" na_maquina 'XDG_RUNTIME_DIR=/run/user/$(id -u) wpctl status | grep -q PipeWire'
        teste "Firefox instalado" na_maquina 'firefox --version'
    fi
    foto 2-xfce
    if [[ $MODO == completo ]]; then
        if LIMITE=900 teste "instala em um disco vazio" na_maquina \
            "printf '%s\n' '$SENHA_ATUAL' '$SENHA_CONTA' | sudo -S -p '' instalar auto /dev/sda $CONTA maquina-teste 2>&1"; then instalou=sim; fi
    fi
else foto 1-parou-aqui; fi
desligar

if [[ ${instalou:-} == sim ]]; then
    diga "2. Sistema instalado, em modo BIOS"
    CONTA_ATUAL=$CONTA SENHA_ATUAL=$SENHA_CONTA
    ligar bios disco
    if teste "inicia pelo disco com a conta nova" esperar_inicio; then
        conferir_sistema
        teste "raiz no disco, gravável"  na_maquina 'findmnt -no FSTYPE,OPTIONS / | grep -q "^ext4 *rw"'
        teste "nome da máquina"          na_maquina '[ "$(hostname)" = maquina-teste ]'
        teste "usuário da ISO removido"  na_maquina "[ '$USUARIO' = '$CONTA' ] || ! id '$USUARIO'"
    fi
    foto 3-instalado-bios
    desligar
fi

if [[ $MODO == completo ]]; then
    if [[ -s $OVMF_CODE && -s $OVMF_VARS ]]; then
        diga "3. ISO em modo UEFI"
        CONTA_ATUAL=$USUARIO SENHA_ATUAL=$SENHA
        ligar uefi iso
        teste "inicia em UEFI pela ISO" esperar_inicio && teste "firmware UEFI em uso" na_maquina '[ -d /sys/firmware/efi ]'
        foto 4-iso-uefi
        desligar
        if [[ ${instalou:-} == sim ]]; then
            diga "4. Sistema instalado, em modo UEFI"
            CONTA_ATUAL=$CONTA SENHA_ATUAL=$SENHA_CONTA
            ligar uefi disco
            teste "inicia em UEFI pelo disco" esperar_inicio && teste "partição EFI montada" na_maquina 'findmnt /boot/efi'
            foto 5-instalado-uefi
            desligar
        fi
    else diga "3. UEFI não testado: firmware OVMF não encontrado"; fi
fi

diga ""
diga "Resultado: $bons certos, $ruins com falha. Fotos da tela em saida/teste-*.png"
if [[ -n ${SUDO_UID:-} ]]; then chown "$SUDO_UID" "$REGISTRO" "$SAIDA"/teste-*.png 2>/dev/null || true; fi
((ruins == 0))
