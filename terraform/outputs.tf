output "kubeconfig" {
  value     = module.kube-hetzner.kubeconfig
  sensitive = true
}

output "cluster_name" {
  value = module.kube-hetzner.cluster_name
}
