#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

HANOIS_IMAGE=${HANOIS_IMAGE:-127.0.0.1:5000/hanois:$(date -u +%Y%m%d%H%M%S)-$$}
context=$(kubectl config current-context)
namespace=${HANOIS_NAMESPACE:-$(kubectl config view --minify -o 'jsonpath={..namespace}')}
namespace=${namespace:-default}
kube=(kubectl --context "$context" --namespace "$namespace")

echo "Deploying $HANOIS_IMAGE to $context / $namespace"
case ${1:-} in
    --update-google) configure=true ;;
    "")
        existing=$("${kube[@]}" get secret hanois-google --ignore-not-found -o name)
        configure=false
        if [[ -z $existing ]]; then
            configure=true
        fi
        ;;
    *) echo "Usage: ./run.sh [--update-google]" >&2; exit 2 ;;
esac

if [[ $configure == true ]]; then
    set +x
    IFS= read -r -p "Google OAuth client ID: " client_id
    IFS= read -rs -p "Google OAuth client secret: " client_secret
    echo
    if [[ -z $client_id || -z $client_secret ]]; then
        echo "Both Google credentials are required." >&2
        exit 1
    fi
    printf 'client-id=%s\nclient-secret=%s\n' "$client_id" "$client_secret" |
        "${kube[@]}" create secret generic hanois-google --from-env-file=/dev/stdin --dry-run=client -o yaml |
        "${kube[@]}" apply --server-side --field-manager=hanois -f -
    unset client_id client_secret
fi
registry_ready() {
    curl -fsS --max-time 2 http://127.0.0.1:5000/v2/ >/dev/null 2>&1
}

if [[ $HANOIS_IMAGE == 127.0.0.1:5000/* ]] && ! registry_ready; then
    command -v curl >/dev/null
    if docker container inspect hanois-registry >/dev/null 2>&1; then
        docker start hanois-registry
    else
        docker run -d --name hanois-registry --restart unless-stopped \
            -p 127.0.0.1:5000:5000 -v hanois-registry-data:/var/lib/registry registry:2
    fi
    for attempt in {1..20}; do
        if registry_ready; then
            break
        fi
        sleep 1
    done
    if ! registry_ready; then
        echo "Registry unavailable. Check docker logs hanois-registry." >&2
        exit 1
    fi
fi

docker build -t "$HANOIS_IMAGE" .
docker push "$HANOIS_IMAGE"

awk -v image="$HANOIS_IMAGE" '/image: hanois:local$/ { $0 = "          image: " image } { print }' kubernetes.yaml |
    "${kube[@]}" apply -f -
"${kube[@]}" rollout status deployment/hanois --timeout=5m
echo "Ready at https://poc.hanois.lab-2.paleglyph.com/"
