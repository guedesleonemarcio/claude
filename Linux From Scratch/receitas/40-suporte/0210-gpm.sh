# GPM-1.20.7
# Livro: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/gpm.html
FONTES=(gpm-1.20.7.tar.bz2 gpm-1.20.7-consolidated-1.patch gpm-1.20.7-gcc15_fixes-1.patch)

construir() {
patch -Np1 -i ../gpm-1.20.7-consolidated-1.patch
patch -Np1 -i ../gpm-1.20.7-gcc15_fixes-1.patch
./autogen.sh
./configure --prefix=/usr --sysconfdir=/etc ac_cv_path_emacs=no
make

make install

install-info --dir-file=/usr/share/info/dir           \
             /usr/share/info/gpm.info

rm -fv /usr/lib/libgpm.a
ln -sfv libgpm.so.2.1.0 /usr/lib/libgpm.so
install -v -m644 conf/gpm-root.conf /etc

install -v -m755 -d /usr/share/doc/gpm-1.20.7/support
install -v -m644    doc/support/*                     \
                    /usr/share/doc/gpm-1.20.7/support
install -v -m644    doc/{FAQ,HACK_GPM,README*}        \
                    /usr/share/doc/gpm-1.20.7

cat > /usr/lib/systemd/system/gpm.service << "EOF"
[Unit]
Description=Mouse no console (gpm)
ConditionPathExists=/dev/input/mice

[Service]
ExecStart=/usr/sbin/gpm -D -m /dev/input/mice -t imps2

[Install]
WantedBy=multi-user.target
EOF
}
