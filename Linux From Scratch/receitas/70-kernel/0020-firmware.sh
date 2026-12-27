# Firmware de vídeo (AMD, Intel), Wi-Fi, Bluetooth e rede com fio
# Só as famílias com driver neste kernel, comprimidas em zstd.
FONTES=(linux-firmware-20261224.tar.xz)

construir() {
local destino familia
destino=$(cd .. && pwd)/pronto
rm -rf "$destino"
mkdir -p "$destino"
# Uma família por thread: a compressão usa um processador só.
for familia in amdgpu/ radeon/ i915/ \
    intel/iwlwifi/ iwlwifi- ath9k_htc/ ath10k/ ath11k/ ath12k/ carl9170 htc_ ar9271 ar7010 ar5523 \
    rtlwifi/ rtw88/ rtw89/ rt2 rt3 rt7 mediatek/mt7 mediatek/WIFI mt7 brcm/ cypress/ mrvl/ mwl8k/ \
    rsi rtl_nic/ tigon/ bnx2/ bnx2x/ e100/ \
    intel/ibt- rtl_bt/ mediatek/BT_ qca/ ar3k/ ath3k; do
    echo "$familia"
done | xargs -P "$NUCLEOS" -I{} ./copy-firmware.sh --zstd -p {} "$destino"

[[ -e $destino/amdgpu/polaris10_mc.bin.zst ]] || erro "firmware da RX 580 (polaris10) não encontrado"
compgen -G "$destino/intel/iwlwifi/*.zst" > /dev/null || erro "firmware de Wi-Fi Intel não encontrado"
compgen -G "$destino/rtl_bt/*.zst" > /dev/null || erro "firmware de Bluetooth não encontrado"

mkdir -p /usr/lib/firmware
cp -a "$destino/." /usr/lib/firmware/
chown -R root:root /usr/lib/firmware
install -Dm644 -t /usr/share/licenses/linux-firmware WHENCE
}
