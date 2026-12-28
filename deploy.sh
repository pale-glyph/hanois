#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Use a fresh tag so a repeated deployment rolls out rebuilt local images.
export TAG="local-$(date +%s)-$$"
export PREFIX=hanois
images=()
for name in api web googlehealth projection; do
  images+=("$PREFIX/$name:$TAG")
done

kube=()
loader=${LOADER:-auto}
if [[ $loader == auto ]]; then
  if [[ -f /etc/rancher/k3s/k3s.yaml && -z ${KUBECONFIG:-} ]]; then
    loader=k3s
  else
    context=$(kubectl config current-context)
    case "$context" in
      kind-*) loader=kind ;;
      k3d-*) loader=k3d ;;
      docker-desktop) loader=docker ;;
      *) loader=minikube ;;
    esac
  fi
fi

case "$loader" in
  k3s)
    config=/etc/rancher/k3s/k3s.yaml
    if (( EUID != 0 )); then
      kube=(sudo)
    fi
    kube+=(env "KUBECONFIG=$config")
    ;;
  kind|k3d|minikube|docker)
    context=$(kubectl config current-context)
    case "$loader" in
      kind) kind get clusters | grep -Fx -- "${context#kind-}" ;;
      k3d) k3d cluster list -o json >/dev/null ;;
      minikube) minikube -p "$context" status >/dev/null ;;
      docker) echo "Using the shared Docker image store for $context" ;;
    esac
    kube=()
    ;;
  *) echo "Unknown LOADER: $loader" >&2; exit 1 ;;
esac

"${kube[@]}" kubectl get nodes
chart=deploy/hanois
values=(-f deploy/example.yaml --set-string "defaults.tag=$TAG")
helm lint "$chart" "${values[@]}"
sh build-images.sh

case "$loader" in
  k3s) docker save "${images[@]}" | "${kube[@]}" k3s ctr images import - ;;
  kind) kind load docker-image --name "${context#kind-}" "${images[@]}" ;;
  k3d) k3d image import -c "${context#k3d-}" "${images[@]}" ;;
  minikube)
    for image in "${images[@]}"; do
      minikube -p "$context" image load "$image"
    done
    ;;
esac

"${kube[@]}" helm upgrade --install dev "$chart" "${values[@]}" \
  --namespace hanois --create-namespace --wait --timeout 5m
"${kube[@]}" kubectl -n hanois get pods,svc,cronjobs
echo "Open http://localhost:8081/ after running:"
printf '%q ' "${kube[@]}" kubectl -n hanois port-forward svc/dev-web 8081:8080
echo
