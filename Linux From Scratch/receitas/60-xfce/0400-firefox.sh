# Firefox ESR, o programa pronto da Mozilla em português
# Compilar o Firefox somaria horas e perto de 10 GB; o pronto é o mesmo código, assinado.
FONTES=(firefox-153.9.0esr.tar.xz)

construir() {
[[ -x firefox && -s libxul.so ]] || erro "o pacote do Firefox não tem o conteúdo esperado"
rm -rf /opt/firefox
mkdir -p /opt/firefox/distribution
cp -a . /opt/firefox/
chown -R root:root /opt/firefox

# A pasta é do root: quem atualiza é o comando "atualizar-firefox".
cat > /opt/firefox/distribution/policies.json << "FIM"
{
  "policies": {
    "DisableAppUpdate": true,
    "DontCheckDefaultBrowser": true
  }
}
FIM

cat > /usr/bin/firefox << "FIM"
#!/bin/sh
exec /opt/firefox/firefox "$@"
FIM
chmod 755 /usr/bin/firefox

local t
for t in 16 32 48 64 128; do
    install -Dm644 "browser/chrome/icons/default/default$t.png" "/usr/share/icons/hicolor/${t}x$t/apps/firefox.png"
done

mkdir -p /usr/share/applications
cat > /usr/share/applications/firefox.desktop << "FIM"
[Desktop Entry]
Type=Application
Name=Firefox
GenericName=Web Browser
GenericName[pt_BR]=Navegador
Comment=Browse the Web
Comment[pt_BR]=Navegue na internet
Exec=firefox %u
Icon=firefox
Terminal=false
StartupNotify=true
StartupWMClass=firefox
Categories=Network;WebBrowser;
MimeType=text/html;application/xhtml+xml;x-scheme-handler/http;x-scheme-handler/https;
FIM

mkdir -p /etc/xdg
cat > /etc/xdg/mimeapps.list << "FIM"
[Default Applications]
text/html=firefox.desktop
application/xhtml+xml=firefox.desktop
x-scheme-handler/http=firefox.desktop
x-scheme-handler/https=firefox.desktop
FIM

LD_LIBRARY_PATH=/opt/firefox ldd /opt/firefox/libxul.so | grep 'not found' && erro "faltam bibliotecas para o Firefox"
/opt/firefox/firefox --version
}
