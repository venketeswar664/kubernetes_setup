#!/usr/bin/env bash
set -euo pipefail
echo "Run this on the MASTER to get the join command:"
echo "  kubeadm token create --print-join-command"
echo
echo "Then paste the output here (on the WORKER) after verifying:"
getent hosts fm.vpn
