#!/bin/bash
set -e

echo "=== 1. Tao swap file tam 1G (tranh loi OOM tren t3.nano) ==="
if [ ! -f /swapfile ]; then
    sudo fallocate -l 1G /swapfile || sudo dd if=/dev/zero of=/swapfile bs=1M count=1024
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

echo "=== 2. Bat IP Forwarding ==="
echo "net.ipv4.ip_forward = 1" | sudo tee /etc/sysctl.d/99-nat-forward.conf
sudo sysctl -p /etc/sysctl.d/99-nat-forward.conf

echo "=== 3. Cai iptables-services va cau hinh MASQUERADE ==="
sudo dnf install -y iptables-services || sudo yum install -y iptables-services
sudo systemctl enable --now iptables

IFACE=$(ip route | awk '/default/ {print $5; exit}')
sudo iptables -t nat -C POSTROUTING -o "$IFACE" -j MASQUERADE 2>/dev/null || \
    sudo iptables -t nat -A POSTROUTING -o "$IFACE" -j MASQUERADE

sudo service iptables save
echo "=== Hoan tat cau hinh NAT Instance tren interface $IFACE ==="
