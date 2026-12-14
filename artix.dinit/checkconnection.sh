#!/usr/bin/env bash
set -uo pipefail

online() { curl -fsS --max-time 5 -o /dev/null https://artixlinux.org 2>/dev/null \
           || ping -c1 -W3 1.1.1.1 >/dev/null 2>&1; }

if online; then echo "Internet OK"; exit 0; fi
echo "Belum ada koneksi, mencoba beberapa cara..."

# 1. NetworkManager
if command -v nmcli >/dev/null; then
  nmcli radio wifi on 2>/dev/null || true
  sleep 2; online && { echo "OK via NetworkManager (ethernet/profil tersimpan)"; exit 0; }
  if [[ -t 0 ]]; then
    nmcli device wifi list
    read -rp "SSID (kosong = lewati): " ssid
    if [[ -n "$ssid" ]]; then
      read -rsp "Password: " pass; echo
      nmcli device wifi connect "$ssid" password "$pass" && online && { echo "OK via nmcli"; exit 0; }
    fi
  fi
fi

# 2. iwd
if command -v iwctl >/dev/null; then
  dev=$(iwctl station list 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | awk '/station/{print $2; exit}')
  if [[ -n "${dev:-}" && -t 0 ]]; then
    iwctl station "$dev" scan; sleep 2
    iwctl station "$dev" get-networks
    read -rp "SSID (kosong = lewati): " ssid
    if [[ -n "$ssid" ]]; then
      iwctl station "$dev" connect "$ssid" && sleep 3 && online && { echo "OK via iwd"; exit 0; }
    fi
  fi
fi

# 3. DHCP manual untuk kabel LAN
if command -v dhcpcd >/dev/null; then
  for ifc in $(ls /sys/class/net | grep -vE '^(lo|wl)'); do
    ip link set "$ifc" up; dhcpcd -w "$ifc" 2>/dev/null
    online && { echo "OK via dhcpcd ($ifc)"; exit 0; }
  done
fi

echo "GAGAL: tidak ada koneksi. Cek rfkill list, ip link, atau hubungkan manual."
exit 1
