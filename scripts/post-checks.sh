#!/usr/bin/env bash
set -euo pipefail
set -x
curl -sk https://fm.vpn:6443/healthz && echo
kubectl get nodes -o wide
kubectl -n kube-system get pods -owide
kubectl -n calico-system get pods -owide
kubectl run test-pod --image=nginx --restart=Never --image-pull-policy=IfNotPresent || true
kubectl wait --for=condition=Ready pod/test-pod --timeout=90s || true
kubectl delete pod test-pod --ignore-not-found
