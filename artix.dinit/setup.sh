#!/usr/bin/env bash
set -euo pipefail

HOSTNAME="${HOSTNAME_NEW:-artix}"
USERNAME="${USERNAME_NEW:?isi USERNAME_NEW}"
TZ="${TZ_NEW:-Asia/Jakarta}"
LOCALE="${LOCALE_NEW:-en_US.UTF-8}"

# waktu & locale
ln -sf "/usr/share/zoneinfo/$TZ" /etc/localtime
hwclock --systohc
sed -i "s/^#\(${LOCALE} UTF-8\)/\1/" /etc/locale.gen
locale-gen
echo "LANG=$LOCALE" > /etc/locale.conf

# hostname
echo "$HOSTNAME" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1 localhost
::1       localhost
127.0.1.1 $HOSTNAME.localdomain $HOSTNAME
EOF

# user
id "$USERNAME" &>/dev/null || useradd -mG wheel,video,audio,input "$USERNAME"
echo "Password root:";    passwd root
echo "Password $USERNAME:"; passwd "$USERNAME"
sed -i 's/^# \(%wheel ALL=(ALL:ALL) ALL\)/\1/' /etc/sudoers

# bootloader
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=Artix
grub-mkconfig -o /boot/grub/grub.cfg

# enable service dinit (dilewati kalau service file tidak ada)
ENABLE=(dbus elogind NetworkManager greetd bluetoothd zramen earlyoom thermald ananicy tlp firewalld)
mkdir -p /etc/dinit.d/boot.d
for s in "${ENABLE[@]}"; do
  if [[ -e "/etc/dinit.d/$s" ]]; then
    ln -sf "../$s" "/etc/dinit.d/boot.d/$s"
    echo "enabled: $s"
  else
    echo "SKIP (tidak ada): $s"
  fi
done

echo "Setup selesai."
