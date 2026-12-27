# rust-binario
FONTES=(rust-1.97.1-x86_64-unknown-linux-gnu.tar.xz)

construir() {
# Ferramenta de construção do librsvg. Fica em /opt e não vai para a ISO.
rm -rf /opt/rustc-1.97.1
./install.sh --prefix=/opt/rustc-1.97.1 --disable-ldconfig --components=rustc,cargo,rust-std-x86_64-unknown-linux-gnu
ln -sfn rustc-1.97.1 /opt/rustc
}
