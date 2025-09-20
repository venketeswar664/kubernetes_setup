#!/usr/bin/env bash
set -euo pipefail
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/calico.yaml
