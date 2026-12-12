set -e
R=/root/os/root; K=/root/os/src/linux-source-7.0.0; V=$(make -s -C $K kernelrelease); I=/root/os/iso
rm -rf $R/usr/lib/modules/*-swift* $R/boot/*-swift*
make -s -C $K INSTALL_MOD_PATH=$R/usr INSTALL_MOD_STRIP=1 modules_install
rm -f $R/usr/lib/modules/$V/build $R/usr/lib/modules/$V/source
cp $K/arch/x86/boot/bzImage $R/boot/vmlinuz-$V; cp $K/.config $R/boot/config-$V
chroot $R depmod $V
chroot $R update-initramfs -c -k $V
chroot $R apt-get clean
rm -rf $I; mkdir -p $I/live $I/boot/grub
cp $R/boot/vmlinuz-$V $I/live/vmlinuz; cp $R/boot/initrd.img-$V $I/live/initrd
mksquashfs $R $I/live/filesystem.squashfs -comp zstd -Xcompression-level 17 -b 256K -noappend -quiet -no-progress -wildcards -e 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*' usr/sbin/policy-rc.d
B="boot=live components quiet loglevel=3 zswap.enabled=0 live-config.noautologin"
cat > $I/boot/grub/grub.cfg <<G
set default=0
set timeout=5
menuentry "SwiftOS (live)" { linux /live/vmlinuz $B; initrd /live/initrd }
menuentry "SwiftOS - copy to RAM (fast, needs 4 GB+)" { linux /live/vmlinuz $B toram; initrd /live/initrd }
menuentry "SwiftOS - safe graphics" { linux /live/vmlinuz $B nomodeset; initrd /live/initrd }
G
grub-mkrescue -o /root/os/SwiftOS-1.0-x86_64.iso $I -- -volid SWIFTOS
echo KERNEL $V
