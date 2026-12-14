#!/usr/bin/env bash
set -euo pipefail

TARGET="${TARGET:-/mnt}"

BOOT_PKGS=(
  grub
  efibootmgr
)

BASE_PKGS=(
  base
  base-devel
  linux-zen
  linux-zen-headers
  linux-firmware
  intel-ucode
)

DRIVER_PKGS=(
  mesa
  intel-media-driver
  libva-intel-driver
  vpl-gpu-rt
  libvpl
  vulkan-intel
)

SERVICE_PKGS=(
  dinit
  elogind-dinit
  dbus-dinit
  networkmanager-dinit
  iwd-dinit
  dhcpcd-dinit
  dnsmasq-dinit
  firewalld-dinit
  hostapd-dinit
  openssh-dinit
  zramen-dinit
  tlp-dinit
  tlp-pd
  tlp-rdw
  power-profiles-daemon-dinit
  earlyoom-dinit
  thermald-dinit
  ananicy-dinit
  greetd-dinit
  greetd-tuigreet
)

FONTS_PKGS=(
  fontconfig
  noto-fonts
  noto-fonts-emoji
  noto-fonts-cjk
  ttf-liberation
  ttf-dejavu
)

AUDIO_PKGS=(
  pipewire
  pipewire-dinit
  pipewire-pulse
  pipewire-pulse-dinit
  pipewire-alsa
  pipewire-jack
  gst-plugin-pipewire
  libpulse
  wireplumber
)

BLUETOOTH_PKGS=(
  bluez
  bluez-dinit
  bluez-utils
)

DESKTOP_PKGS=(
  niri
  labwc
  xwayland-satellite
  xdg-desktop-portal-wlr
  xdg-desktop-portal-gtk
  xdg-utils
)

ADD_PKGS=(
  kitty
  pcmanfm-qt
  nano
  git
  curl
  wget
  btop
  smartmontools
)

ALL_PKGS=(
  "${BOOT_PKGS[@]}"
  "${BASE_PKGS[@]}"
  "${DRIVER_PKGS[@]}"
  "${SERVICE_PKGS[@]}"
  "${FONTS_PKGS[@]}"
  "${AUDIO_PKGS[@]}"
  "${BLUETOOTH_PKGS[@]}"
  "${DESKTOP_PKGS[@]}"
  "${ADD_PKGS[@]}"
)

mountpoint -q "$TARGET" || { echo "ERROR: $TARGET belum di-mount"; exit 1; }
mountpoint -q "$TARGET/boot" || { echo "ERROR: $TARGET/boot belum di-mount"; exit 1; }

basestrap "$TARGET" "${ALL_PKGS[@]}"
fstabgen -U "$TARGET" >> "$TARGET/etc/fstab"
echo "Package selesai. Cek $TARGET/etc/fstab sebelum lanjut."
