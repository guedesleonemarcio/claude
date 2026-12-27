# Usuário padrão (o instalador troca pelo que a pessoa escolher)
FONTES=()

construir() {
groupadd -fg 86 netdev
groupadd -fr pipewire             # prioridade de tempo real para o som
if ! id "$USUARIO" &> /dev/null; then useradd -m -g users -s /bin/bash "$USUARIO"; fi
usermod -aG wheel,audio,video,input,netdev,cdrom,pipewire "$USUARIO"
{ set +x; } 2>/dev/null          # não registrar a senha no log
printf '%s:%s\n' "$USUARIO" "$SENHA" root "$SENHA" | chpasswd
set -x
pwck -qr || true
}
