# cargo-c-0.10.24
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/cargo-c.html
FONTES=(cargo-c-0.10.24.tar.gz cargo-c-0.10.24-Cargo.lock)
PESADO=1

construir() {
cp ../cargo-c-0.10.24-Cargo.lock Cargo.lock

export LIBSQLITE3_SYS_USE_PKG_CONFIG=1

cargo build --release

install -vm755 target/release/cargo-{capi,cbuild,cinstall,ctest} /usr/bin/

unset LIBSQLITE3_SYS_USE_PKG_CONFIG
}
