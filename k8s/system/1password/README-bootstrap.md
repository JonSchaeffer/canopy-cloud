# 1Password Bootstrap

1Password Connect requires two secrets to exist before Flux can manage it.
These must be created manually once after the cluster is provisioned.

## Steps

1. Download your `1password-credentials.json` from 1Password (Integrations > Connect Server)
2. Create a Connect token in 1Password
3. Apply both secrets to the cluster:

```sh
# credentials file
kubectl create secret generic onepassword-secret \
  --from-file=1password-credentials.json \
  --namespace kube-system

# connect token
kubectl create secret generic onepass-token \
  --from-literal=token=<your-connect-token> \
  --namespace kube-system
```

After these secrets exist, Flux will reconcile 1Password Connect and the
ClusterSecretStore successfully. All subsequent secrets are managed via
ExternalSecret resources — no more manual `kubectl create secret`.

## 1Password Vault

Create a vault named `canopy-cloud` in 1Password. All app secrets should be
stored here as individual items.
