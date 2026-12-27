#!/bin/bash
# Prepara o ambiente isolado e executa uma receita nele.
# Roda sempre dentro de "unshare --mount --pid --fork --kill-child": tudo o que é
# montado aqui some sozinho quando o processo termina, mesmo que ele seja morto.
# Assim não sobra /dev montado dentro da árvore nem processo perdido.
#
# uso: entrar.sh cruzado|chroot|shell [FASE/NOME.sh]
set -e
MODO=$1
RECEITA=${2:-}
: "${LFS:?}" "${PASTA_FONTES:?}" "${NUCLEOS:?}"

mkdir -p "$LFS/build/fontes"
mount --bind "$PASTA_FONTES" "$LFS/build/fontes"

# Pacotes pequenos: a pasta de trabalho fica na memória e some junto com o processo.
if [[ -n ${OBRA_RAM:-} ]]; then
    mkdir -p "$LFS/build/obra"
    dono=0
    [[ $MODO != cruzado ]] || dono=$(id -u lfs)
    mount -t tmpfs -o "size=$OBRA_RAM,mode=755,uid=$dono,gid=$dono" tmpfs "$LFS/build/obra"
fi

comuns=(
    "TERM=$([[ $MODO == shell ]] && echo "${TERM:-linux}" || echo dumb)"
    "NUCLEOS=$NUCLEOS"
    "MAKEFLAGS=-j$NUCLEOS"
    "NINJAJOBS=$NUCLEOS"
    "TESTSUITEFLAGS=-j$NUCLEOS"
    "CMAKE_BUILD_PARALLEL_LEVEL=$NUCLEOS"
    "CARGO_BUILD_JOBS=$NUCLEOS"
    "EM_PARALELO=${EM_PARALELO:-}"
)

if [[ $MODO == cruzado ]]; then
    # O LFS exige que /bin/sh seja o bash. No Debian é o dash; a troca vale só
    # neste espaço de montagem, o sistema da VM não muda.
    sh_real=$(readlink -f /bin/sh)
    bash_real=$(readlink -f /bin/bash)
    [[ $sh_real == "$bash_real" ]] || mount --bind "$bash_real" "$sh_real"
    cd /
    exec setpriv --reuid=lfs --regid=lfs --init-groups \
        env -i HOME=/home/lfs "${comuns[@]}" LC_ALL=POSIX \
        LFS="$LFS" LFS_TGT=x86_64-lfs-linux-gnu \
        PATH="$LFS/tools/bin:/usr/bin" CONFIG_SITE="$LFS/usr/share/config.site" \
        /bin/bash "$LFS/build/scripts/lib/executar-receita.sh" "$LFS/build" "$RECEITA"
fi

mkdir -p "$LFS"/{dev,proc,sys,run}
mount --bind /dev "$LFS/dev"
mount -t devpts devpts -o gid=5,mode=0620 "$LFS/dev/pts"
mount -t proc proc "$LFS/proc"
mount -t sysfs -o ro sysfs "$LFS/sys"
mount -t tmpfs tmpfs "$LFS/run"
if [[ -h $LFS/dev/shm ]]; then
    install -d -m 1777 "$LFS$(realpath /dev/shm)"
else
    mount -t tmpfs -o nosuid,nodev tmpfs "$LFS/dev/shm"
fi
mkdir -p "$LFS/run/lock" "$LFS/run/systemd/resolve"
# /etc/resolv.conf da árvore já aponta para cá, como no sistema final.
cp -L /etc/resolv.conf "$LFS/run/systemd/resolve/stub-resolv.conf"

caminho=/usr/bin:/usr/sbin
[[ -d $LFS/opt/rustc/bin ]] && caminho+=:/opt/rustc/bin
comuns+=(
    HOME=/root "PATH=$caminho"
    XORG_PREFIX=/usr
    "XORG_CONFIG=--prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-static"
    CARGO_NET_RETRY=10
    CARGO_HTTP_CAINFO=/etc/pki/tls/certs/ca-bundle.crt
    PIP_NO_INPUT=1
)
# A partir do suporte já existe o locale C.UTF-8, que várias ferramentas exigem.
case $RECEITA in
    20-*|30-*) ;;
    40-*|50-*|60-*) comuns+=(LC_ALL=C.UTF-8 CONFIG_SITE=/build/scripts/lib/config.site) ;;
    *) comuns+=(LC_ALL=C.UTF-8) ;;
esac

if [[ $MODO == shell ]]; then
    exec chroot "$LFS" /usr/bin/env -i "${comuns[@]}" 'PS1=(arvore opc) \w # ' /bin/bash --norc
fi
exec chroot "$LFS" /usr/bin/env -i "${comuns[@]}" \
    /bin/bash /build/scripts/lib/executar-receita.sh /build "$RECEITA"
