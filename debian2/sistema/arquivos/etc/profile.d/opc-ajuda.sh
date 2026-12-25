# Lembrete exibido ao entrar pelo console em modo texto
if [ -t 1 ] && [ -z "$DISPLAY" ] && [ -z "$SSH_CONNECTION" ]; then
    echo
    echo "  grafico    abre o ambiente gráfico (XFCE)"
    echo "  texto      volta ao modo texto"
    echo "  nmtui      configura a rede e o Wi-Fi"
    if [ -d /run/live/medium ]; then
        echo "  instalar   instala o sistema no disco (Calamares)"
    fi
    echo
fi
