# FFmpeg-9.0.1, só com os codecs próprios: vídeo H.264 e som AAC no Firefox,
# com aceleração da placa de vídeo quando houver
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/ffmpeg.html
FONTES=(ffmpeg-9.0.1.tar.xz)
OPCIONAL=1

construir() {
./configure --prefix=/usr       \
            --enable-gpl        \
            --enable-version3   \
            --disable-static    \
            --enable-shared     \
            --disable-debug     \
            --disable-doc       \
            --disable-ffplay    \
            --disable-vulkan    \
            --enable-vaapi
make

make install
}
