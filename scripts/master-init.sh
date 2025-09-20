#!/usr/bin/env bash
set -euo pipefail
WG_IP=$(ip -4 addr show wg0 | awk '/inet /{print $2}' | cut -d/ -f1 || true)
if [[ -z "${WG_IP:-}" ]]; then
  echo "WG_IP could not be detected. Set it manually:"
  echo "  export WG_IP=<your-master-wireguard-ip>"
  exit 1
fi
workdir="$(pwd)"
cp -f "${workdir}/examples/kubeadm-init.yaml" ./kubeadm-init.yaml
sed -i "s#<<MASTER_WG_IP>>#${WG_IP}#g" ./kubeadm-init.yaml
kubeadm init --config ./kubeadm-init.yaml
mkdir -p "$HOME/.kube"
cp -f /etc/kubernetes/admin.conf "$HOME/.kube/config"
chown "$(id -u)":"$(id -g)" "$HOME/.kube/config"
