# Development deployment

One release groups four Deployments, two ClusterIP Services and a suspended scheduler. Use a development cluster with bound ServiceAccount token projection, cluster DNS, kubectl and Helm 4. ## Local installation

Run `./deploy.sh` from the checkout with Docker, kubectl and Helm installed. The script builds and imports all four images with a fresh tag, installs or upgrades release dev in namespace hanois, waits for readiness and prints the localhost port-forward command. Run that command in a separate terminal. Repeat the script to deploy changes.

On a single-node k3s server the script uses /etc/rancher/k3s/k3s.yaml and sudo for cluster access when KUBECONFIG is unset. Otherwise it uses the current context for kind, k3d, Minikube or Docker Desktop with shared images. Install the corresponding cluster CLI. Set LOADER to k3s, kind, k3d, minikube or docker to select explicitly. The workers idle and the scheduler stays suspended. Data services below are optional.

## Manual installation

For a local kind cluster with Docker, run from the root:

```sh
kind create cluster --name hanois
sh build-images.sh
kind load docker-image --name hanois hanois/api:dev hanois/web:dev hanois/googlehealth:dev hanois/projection:dev
helm lint deploy/hanois -f deploy/example.yaml
helm template dev deploy/hanois -f deploy/example.yaml
helm upgrade --install dev deploy/hanois -f deploy/example.yaml --namespace hanois --create-namespace --wait
kubectl -n hanois get pods,svc,cronjobs
kubectl -n hanois port-forward svc/dev-web 8081:8080
```

Open http://localhost:8081/ and check /api/health through the same origin. For direct access use `kubectl -n hanois port-forward svc/dev-api 8080:8080`. Operators provide ingress, protected transport and TLS. For remote clusters push each image to a reachable registry and set workloads.<name>.repository and scheduler.repository. Use a unique defaults.tag per build or set individual tag overrides. Repeat the upgrade command with updated values. Override replicas, resources, probe timing and env per workload. Remove with `helm uninstall dev -n hanois`.

## Optional infrastructure

The skeleton accepts configuration but opens no data connections. For isolated development start the following on a private Docker network. Use a private, untracked postgres.env with POSTGRES_PASSWORD set. Run psql as the bootstrap administrator and create a separate login with `CREATE ROLE planning LOGIN`, set its password interactively with `\password planning`, then run `CREATE DATABASE planning OWNER planning`. Repeat for identity, workouts, nutrition, healthdata and timeline. Revoke PUBLIC connect on each database and grant CONNECT only to its intended roles. Use separate restricted logins for each process accessing a database.

```sh
docker network create hanois-dev
docker run -d --network hanois-dev --name hn-db --env-file postgres.env postgres:17
docker exec -it hn-db psql -U postgres
docker run -d --network hanois-dev --name hn-bus nats:2 -js
docker run -d --network hanois-dev --name hn-cache redis:7
```

These isolated containers require network connectivity from clients. For Kubernetes use operator instances with cluster-reachable addresses. Supply per-workload credentials via existing namespaced Secrets as shown in deploy/example.yaml. Use Npgsql connection strings per domain, authenticated NATS URLs with distinct JetStream subject permissions and Redis endpoints with scoped ACLs. Keep cache data disposable. Restart deployments after rotating environment secrets.

Each workload has its own ServiceAccount with automatic mounting disabled and no RBAC grants. Workers and scheduler get a one-hour token at /var/run/hanois/token for the configured audience. Set verificationConfigMap to mount operator-managed issuer, audience and public JWKS files under /var/run/hanois on the API. Restrict ConfigMap writes and overlap keys during rotation. Authentication and capability enforcement are pending. The scheduler runs /bin/true even if manually launched and remains suspended on its 15-minute schedule. See [workload permissions](domains/infrastructure/workload-permissions.md).
