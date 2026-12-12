#!/bin/bash
# Builds SwiftOS-1.0-x86_64.iso. Needs Ubuntu 24.04 or newer, root, ~30 GB free, internet.
set -e
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
HERE=$(cd "$(dirname "$0")" && pwd); W=/root/os
export DEBIAN_FRONTEND=noninteractive
[ -e $W/root ] && { echo "$W/root already exists - remove or rename it first (check nothing is mounted inside)"; exit 1; }
mkdir -p $W/dl $W/src
apt-get update
apt-get install -y build-essential debootstrap flex bison bc libelf-dev libssl-dev dwarves rsync cpio zstd kmod squashfs-tools xorriso mtools dosfstools grub-pc-bin grub-efi-amd64-bin grub-common curl python3 imagemagick
[ -e /usr/share/debootstrap/scripts/resolute ] || ln -s gutsy /usr/share/debootstrap/scripts/resolute
cp -a $HERE/overlay $HERE/rootfs.sh $HERE/apply.sh $HERE/iso.sh $W/
chmod +x $W/overlay/usr/local/bin/*
# kernel source from the Ubuntu archive
M=http://archive.ubuntu.com/ubuntu
p=$(curl -sf $M/dists/resolute/main/binary-amd64/Packages.gz | zcat | awk '$1=="Package:"{f=($2=="linux-source-7.0.0")} f&&$1=="Filename:"{print $2;exit}')
curl -f -o $W/dl/linux-source.deb $M/$p
dpkg-deb -x $W/dl/linux-source.deb $W/dl/x
tar -C $W/src -xf $W/dl/x/usr/src/linux-source-7.0.0/linux-source-7.0.0.tar.bz2
cp $HERE/cfg/kernel.config $W/src/linux-source-7.0.0/.config
make -C $W/src/linux-source-7.0.0 olddefconfig
make -C $W/src/linux-source-7.0.0 -j$(nproc) bzImage modules
bash $W/rootfs.sh
bash $W/apply.sh
rm -f $W/root/usr/sbin/policy-rc.d
bash $W/iso.sh
echo "DONE: $W/SwiftOS-1.0-x86_64.iso"
