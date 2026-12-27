# Canais e potências de Wi-Fi permitidos em cada país (wireless-regdb)
FONTES=(wireless-regdb-2026.09.03.tar.xz)

construir() {
install -Dm644 -t /usr/lib/firmware regulatory.db regulatory.db.p7s
}
