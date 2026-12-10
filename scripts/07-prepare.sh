#!/usr/bin/env bash
# Prepares the cluster for the timed exercise of session 07 and checks that
# nothing is missing. Run it before the session; it changes nothing that the
# exercise asks you to create.
#
# Usage, from the root of the repository, with kubectl pointing at the lab cluster:
#   ./scripts/07-prepare.sh [profile]
set -euo pipefail

profile="${1:-lab}"
namespace=timed
problems=0

ok() { echo "  ok    $1"; }
fail() { echo "  FAIL  $1"; problems=$((problems + 1)); }

echo "Cluster"
if kubectl get nodes >/dev/null 2>&1; then
  ok "kubectl reaches the cluster ($(kubectl config current-context))"
else
  fail "kubectl cannot reach the cluster; start it with: minikube start -p $profile"
  exit 1
fi

echo "Storage"
default_sc="$(kubectl get storageclass -o jsonpath='{range .items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")]}{.metadata.name}{" "}{end}')"
if [ "$default_sc" = "local-path " ]; then
  ok "local-path is the only default StorageClass"
else
  fail "default StorageClass is '${default_sc:-none}', expected only local-path (see session 05)"
fi

echo "Gateway"
if kubectl get gatewayclass eg >/dev/null 2>&1; then
  ok "GatewayClass eg exists"
else
  fail "GatewayClass eg not found; install Envoy Gateway as in session 06"
fi

echo "Images"
loaded="$(minikube -p "$profile" image ls)"
while read -r image; do
  short="${image#docker.io/}"
  if grep -q -- "$short" <<<"$loaded"; then
    ok "$image"
  else
    fail "$image is not in the cluster; run ./scripts/load-images.sh $profile"
  fi
done < <(grep -v -e '^\s*#' -e '^\s*$' "$(dirname "$0")/../images.txt")

echo "Namespace"
kubectl create namespace "$namespace" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
ok "namespace $namespace exists"

if kubectl get gatewayclass eg >/dev/null 2>&1; then
  kubectl apply -f - >/dev/null <<YAML
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: timed
  namespace: $namespace
spec:
  gatewayClassName: eg
  listeners:
    - name: http
      protocol: HTTP
      port: 80
YAML
  ok "Gateway timed exists in namespace $namespace"
fi

if [ "$problems" -gt 0 ]; then
  echo "$problems problem(s). Fix them before session 07."
  exit 1
fi
echo "Ready for session 07."
