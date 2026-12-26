#!/bin/bash
set -e
R="${S2_ROOT:-/mnt/s2root}"
K="${KREL:-5.17.0-rc4-next-20220217-g21d89a4d51a7}"

echo "--- depmod state ---"
ls -la $R/lib/modules/$K/modules.dep 2>/dev/null || echo "modules.dep missing, running depmod"
sudo depmod -b $R $K 2>&1 | head -5 || true

echo "--- ssh ---"
sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' $R/etc/ssh/sshd_config
grep -n "^PermitRootLogin" $R/etc/ssh/sshd_config
sudo mkdir -p $R/etc/systemd/system/multi-user.target.wants
sudo ln -sf /usr/lib/systemd/system/sshd.service $R/etc/systemd/system/multi-user.target.wants/sshd.service
sudo ln -sf /usr/lib/systemd/system/sshd.service $R/etc/systemd/system/sshd.service 2>/dev/null || true
echo "sshd wanted: $(ls -l $R/etc/systemd/system/multi-user.target.wants/sshd.service 2>/dev/null | wc -l)"

echo "--- hostname ---"
echo surface2 | sudo tee $R/etc/hostname >/dev/null
grep -q surface2 $R/etc/hosts || echo "127.0.1.1 surface2" | sudo tee -a $R/etc/hosts >/dev/null

echo "--- resolv ---"
printf 'nameserver 1.1.1.1\nnameserver 192.168.1.1\n' | sudo tee $R/etc/resolv.conf >/dev/null

echo "--- root shell ---"
sudo chsh -R "$R" -s /bin/bash root 2>/dev/null || true
echo "root entry present: $(sudo grep -c '^root:' "$R/etc/shadow" 2>/dev/null || echo 0)"

echo "--- first boot note ---"
sudo tee $R/root/FIRST-BOOT.txt >/dev/null <<'EOF'
Surface 2 - first boot
==========================
Login: root (local password set at install time)

Bring up wifi:
  ip link set wlan0 up
  iw dev wlan0 scan | grep SSID
  wpa_passphrase "YOUR_SSID" "YOUR_PSK" > /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
  systemctl enable --now wpa_supplicant@wlan0
  dhcpcd wlan0

Then check: ip -4 addr show wlan0
EOF

echo "--- disk usage ---"
sudo du -sh $R 2>/dev/null | tail -1
echo OK
