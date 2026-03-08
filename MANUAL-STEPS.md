# Manual Steps

Things that cannot be automated via GitOps and require manual action at some point.

---

## 1. Hetzner Setup

- [ ] Create a Hetzner Cloud account
- [ ] Generate an API token (Read & Write) and add to `terraform/terraform.tfvars` (gitignored)
- [ ] Run Packer to build the MicroOS snapshot before first `terraform apply`
  - See: https://github.com/kube-hetzner/terraform-hcloud-kube-hetzner#getting-started

---

## 2. Cluster Bootstrap (one-time, after `terraform apply`)

- [ ] Export kubeconfig: `make kubeconfig`
- [ ] Bootstrap Flux: `GITHUB_TOKEN=xxx make flux-bootstrap`

---

## 3. 1Password Bootstrap (chicken-and-egg — must be done before Flux can sync secrets)

- [ ] Create a `canopy-cloud` vault in 1Password ✅
- [ ] Download `1password-credentials.json` from 1Password (Integrations > Connect Server)
- [ ] Create a Connect token in 1Password
- [ ] Apply bootstrap secrets to the cluster:

```sh
kubectl create secret generic onepassword-secret \
  --from-file=1password-credentials.json \
  --namespace kube-system

kubectl create secret generic onepass-token \
  --from-literal=token=<your-connect-token> \
  --namespace kube-system
```

---

## 4. 1Password Vault Items (create these in the `canopy-cloud` vault)

- [ ] `tailscale-client-id` — Tailscale OAuth client ID (password field)
- [ ] `tailscale-client-secret` — Tailscale OAuth client secret (password field)
- [ ] Grafana admin password — item name TBD, update `k8s/monitoring/helmrelease.yaml` to pull from ESO instead of hardcoded `changeme`

---

## 5. Tailscale

- [ ] Create an OAuth client in the Tailscale admin console (Settings > OAuth Clients)
- [ ] Tag the client appropriately (e.g. `tag:k8s-operator`)
- [ ] Store credentials in 1Password (see section 4)

---

## 6. DNS

- [ ] Point your domain(s) at the Hetzner Load Balancer IP after cluster is up
- [ ] Update `placeholder@example.com` in cert-manager ClusterIssuers with your real email
  - `k8s/cert-manager/clusterissuer-staging.yaml`
  - `k8s/cert-manager/clusterissuer-prod.yaml`

---

## 7. GitHub

- [ ] Create the `canopy-cloud` repo under JonSchaeffer
- [ ] `git init && git remote add origin` and push
- [ ] Generate a GitHub token with repo scope for `make flux-bootstrap`
