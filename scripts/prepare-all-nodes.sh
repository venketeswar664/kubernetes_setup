#!/usr/bin/env bash
set -euo pipefail
cat >/etc/modules-load.d/k8s.conf <<'EOF'
br_netfilter
overlay
EOF
modprobe br_netfilter overlay || true
cat >/etc/sysctl.d/99-k8s.conf <<'EOF'
net.ipv4.ip_forward=1
net.bridge.bridge-nf-call-iptables=1
net.bridge.bridge-nf-call-ip6tables=1
vm.overcommit_memory=1
EOF
sysctl --system
swapoff -a || true
sed -i '/ swap / s/^\(.*\)$/#\1/' /etc/fstab || true
grep -q 'fm.vpn' /etc/hosts || echo "10.8.0.25 fm.vpn" >> /etc/hosts
apt-get update
apt-get install -y containerd apt-transport-https curl gpg
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl enable --now containerd
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.29/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-1-29.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-1-29.gpg] https://pkgs.k8s.io/core:/stable:/v1.29/deb/ /" >/etc/apt/sources.list.d/kubernetes.list
apt-get update
apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl
