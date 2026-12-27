# Sqlite-3530400
# Livro: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/sqlite.html
FONTES=(sqlite-autoconf-3530400.tar.gz)

construir() {
./configure --prefix=/usr     \
            --disable-static  \
            --enable-fts{4,5} \
            CPPFLAGS="-D SQLITE_ENABLE_COLUMN_METADATA=1 \
                      -D SQLITE_ENABLE_UNLOCK_NOTIFY=1   \
                      -D SQLITE_ENABLE_DBSTAT_VTAB=1     \
                      -D SQLITE_SECURE_DELETE=1"

make LDFLAGS.rpath=""

make install
}
