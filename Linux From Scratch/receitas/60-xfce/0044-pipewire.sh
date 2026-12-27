# PipeWire-1.6.8 (som; atende também aos programas feitos para PulseAudio e ALSA)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/pipewire.html
FONTES=(pipewire-1.6.8.tar.bz2)

construir() {
mkdir -p build
cd    build

meson setup ..                 \
      --prefix=/usr            \
      --buildtype=release      \
      -D session-managers="[]" \
      -D gstreamer=disabled    \
      -D gstreamer-device-provider=disabled \
      -D bluez5=enabled        \
      -D dbus=enabled          \
      -D alsa=enabled          \
      -D pipewire-alsa=enabled \
      -D udev=enabled          \
      -D sndfile=enabled       \
      -D libpulse=enabled      \
      -D systemd-user-service=enabled \
      -D libcamera=disabled    \
      -D vulkan=disabled       \
      -D ffmpeg=disabled       \
      -D pw-cat-ffmpeg=disabled \
      -D snap=disabled         \
      -D examples=disabled     \
      -D tests=disabled        \
      -D man=disabled          \
      -D docs=disabled
ninja

ninja install

# Programas que só falam ALSA também saem pelo PipeWire.
mkdir -p /etc/alsa/conf.d
ln -sfn /usr/share/alsa/alsa.conf.d/50-pipewire.conf          /etc/alsa/conf.d/
ln -sfn /usr/share/alsa/alsa.conf.d/99-pipewire-default.conf  /etc/alsa/conf.d/
[[ -s /etc/alsa/conf.d/99-pipewire-default.conf ]] || erro "configuração do ALSA para o PipeWire não encontrada"
}
