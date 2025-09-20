#!/usr/bin/env bash
set -euo pipefail
for f in /etc/kubernetes/{admin.conf,controller-manager.conf,scheduler.conf}; do
  [[ -f "$f" ]] && sed -i 's#server: https://[^:]*:6443#server: https://fm.vpn:6443#g' "$f"
done
kas="/etc/kubernetes/manifests/kube-apiserver.yaml"
if [[ -f "$kas" ]]; then
  cp -a "$kas" "${kas}.bak.$(date +%s)"
  sed -i 's/host: .*/host: 127.0.0.1/' "$kas" || true
fi
etcd="/etc/kubernetes/manifests/etcd.yaml"
if [[ -f "$etcd" ]]; then
  cp -a "$etcd" "${etcd}.bak.$(date +%s)"
  sed -i 's#192\.168\.[0-9]\+\.[0-9]\+#127.0.0.1#g' "$etcd" || true
fi
systemctl restart kubelet
