# PulseAudio-17.0, só as bibliotecas e o pactl: o servidor de som é o PipeWire
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/pulseaudio.html
FONTES=(pulseaudio-17.0.tar.xz)

construir() {
mkdir -p build
cd    build

meson setup ..              \
      --prefix=/usr         \
      --buildtype=release   \
      -D daemon=false       \
      -D doxygen=false      \
      -D man=false          \
      -D tests=false        \
      -D database=simple    \
      -D bluez5=disabled
ninja

ninja install
sed -i '$a autospawn = no' /etc/pulse/client.conf
}
