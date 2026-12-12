set -e
R=/root/os/root
export DEBIAN_FRONTEND=noninteractive LC_ALL=C
debootstrap --variant=minbase --components=main,universe,restricted,multiverse resolute $R http://archive.ubuntu.com/ubuntu
cat > $R/etc/apt/sources.list <<L
deb http://archive.ubuntu.com/ubuntu resolute main universe restricted multiverse
deb http://archive.ubuntu.com/ubuntu resolute-updates main universe restricted multiverse
deb http://security.ubuntu.com/ubuntu resolute-security main universe restricted multiverse
L
cp /etc/resolv.conf $R/etc/resolv.conf
mount -t proc p $R/proc; mount --rbind /sys $R/sys; mount --make-rslave $R/sys; mount --rbind /dev $R/dev; mount --make-rslave $R/dev
printf '#!/bin/sh\nexit 101\n' > $R/usr/sbin/policy-rc.d; chmod +x $R/usr/sbin/policy-rc.d
chroot $R apt-get update -q
chroot $R apt-get -y -q dist-upgrade
chroot $R apt-get -y -q install --no-install-recommends \
 systemd-sysv udev dbus dbus-user-session sudo locales kmod initramfs-tools live-boot live-boot-initramfs-tools zstd \
 linux-firmware wireless-regdb intel-microcode amd64-microcode \
 network-manager network-manager-gnome wpasupplicant iproute2 iputils-ping ca-certificates \
 wayfire wcm waybar fuzzel foot swaybg mako-notifier swaylock swayidle xwayland greetd \
 libgl1-mesa-dri libegl-mesa0 libgles2 mesa-vulkan-drivers \
 xdg-desktop-portal-wlr xdg-desktop-portal-gtk polkitd mate-polkit \
 pipewire pipewire-pulse wireplumber pipewire-alsa pavucontrol \
 thunar thunar-volman gvfs gvfs-backends udisks2 mousepad ristretto mpv file-roller htop epiphany-browser \
 adwaita-icon-theme papirus-icon-theme fonts-inter fonts-noto-core fonts-noto-color-emoji fonts-font-awesome \
 brightnessctl grim slurp wl-clipboard zenity nano less \
 systemd-zram-generator earlyoom upower bluez blueman \
 libnotify-bin tuigreet parted gdisk dosfstools e2fsprogs rsync grub-pc-bin grub-efi-amd64-bin grub2-common efibootmgr
