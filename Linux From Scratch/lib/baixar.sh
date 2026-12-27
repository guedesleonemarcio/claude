#!/bin/bash
# Baixa um arquivo de fontes.txt e confere o hash.
# uso: baixar.sh PASTA HASH ARQUIVO ENDERECO ESPELHO
AQUI=$(dirname "$(readlink -f "$0")")
source "$AQUI/comum.sh"
pasta=$1 hash=$2 arq=$3 url=$4 espelho=$5
destino=$pasta/$arq

# ".ok" guarda o hash já conferido, para não reler gigabytes a cada execução.
if [[ -s $destino && -e $destino.ok && $(< "$destino.ok") == "$hash" ]]; then exit 0; fi
if hash_confere "$hash" "$destino"; then echo "$hash" > "$destino.ok"; echo "conferido  $arq"; exit 0; fi

for endereco in "$url" "$espelho" "$url"; do
    [[ $endereco == - ]] && continue
    # Wi-Fi caiu no meio? Continua do ponto em que parou, em vez de baixar tudo de novo.
    continuar=()
    [[ ! -s $destino.parte ]] || continuar=(-C -)
    curl -fL --silent --show-error --retry 4 --retry-delay 3 --retry-all-errors --connect-timeout 25 \
        --speed-limit 1000 --speed-time 60 "${continuar[@]}" -o "$destino.parte" "$endereco"
    codigo=$?
    # 33, 36 e 416 (código 22): o servidor não aceita continuar; recomeça.
    if ((codigo != 0)) && ((${#continuar[@]})) && ! hash_confere "$hash" "$destino.parte"; then
        case $codigo in 22|33|36)
            rm -f "$destino.parte"
            curl -fL --silent --show-error --retry 4 --retry-delay 3 --connect-timeout 25 \
                --speed-limit 1000 --speed-time 60 -o "$destino.parte" "$endereco"
            codigo=$? ;;
        esac
    fi
    if ((codigo == 0)) || hash_confere "$hash" "$destino.parte"; then
        if hash_confere "$hash" "$destino.parte"; then
            mv -f "$destino.parte" "$destino"
            chmod 644 "$destino"
            echo "$hash" > "$destino.ok"
            echo "baixado  $arq"
            exit 0
        fi
        echo "HASH DIFERENTE  $arq  ($endereco)" >&2
        rm -f "$destino.parte"
    else
        echo "falhou  $arq  ($endereco)" >&2
    fi
done
exit 1
