# Lua-5.4.8 (linguagem das regras do WirePlumber)
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/lua.html
FONTES=(lua-5.4.8.tar.gz lua-5.4.8-shared_library-1.patch)

construir() {
cat > lua.pc << "FIM"
V=5.4
R=5.4.8

prefix=/usr
INSTALL_BIN=${prefix}/bin
INSTALL_INC=${prefix}/include
INSTALL_LIB=${prefix}/lib
INSTALL_MAN=${prefix}/share/man/man1
INSTALL_LMOD=${prefix}/share/lua/${V}
INSTALL_CMOD=${prefix}/lib/lua/${V}
exec_prefix=${prefix}
libdir=${exec_prefix}/lib
includedir=${prefix}/include

Name: Lua
Description: An Extensible Extension Language
Version: ${R}
Requires:
Libs: -L${libdir} -llua -lm -ldl
Cflags: -I${includedir}
FIM

patch -Np1 -i ../lua-5.4.8-shared_library-1.patch
make linux

make INSTALL_TOP=/usr                \
     INSTALL_DATA="cp -d"            \
     INSTALL_MAN=/usr/share/man/man1 \
     TO_LIB="liblua.so liblua.so.5.4 liblua.so.5.4.8" \
     install
install -v -m644 -D lua.pc /usr/lib/pkgconfig/lua.pc
}
