set -e
R=/root/os/root
cp -a /root/os/overlay/. $R/
chown -R root:root $R/etc $R/usr/local
cat > $R/tmp/a.sh <<'A'
set -e
export DEBIAN_FRONTEND=noninteractive LC_ALL=C
apt-get -y -q install --no-install-recommends libnotify-bin
mv /etc/default/grub.swift /etc/default/grub
echo swiftos > /etc/hostname; printf '127.0.0.1 localhost\n127.0.1.1 swiftos\n' > /etc/hosts
echo 'en_US.UTF-8 UTF-8' > /etc/locale.gen; locale-gen; echo LANG=en_US.UTF-8 > /etc/default/locale
id live >/dev/null 2>&1 || useradd -m -s /bin/bash -G sudo,video,audio,netdev,plugdev,input live
echo live:live | chpasswd
echo 'live ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/live; chmod 440 /etc/sudoers.d/live
printf 'network:\n  version: 2\n  renderer: NetworkManager\n' > /etc/netplan/01-nm.yaml 2>/dev/null || true
mkdir -p /etc/NetworkManager/conf.d; printf '[keyfile]\nunmanaged-devices=\n' > /etc/NetworkManager/conf.d/10-globally-managed-devices.conf
systemctl enable greetd NetworkManager earlyoom
systemctl set-default graphical.target
systemctl disable NetworkManager-wait-online.service || true
sed -i 's/PRETTY_NAME=.*/PRETTY_NAME="SwiftOS 1.0 (Ubuntu 26.04 base)"/' /usr/lib/os-release
A
chroot $R bash /tmp/a.sh; rm $R/tmp/a.sh
