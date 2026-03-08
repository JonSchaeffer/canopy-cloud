.PHONY: help cluster-init cluster-apply cluster-destroy flux-bootstrap kubeconfig

TERRAFORM_DIR := terraform
GITHUB_USER   := JonSchaeffer
GITHUB_REPO   := canopy-cloud

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

## Terraform / Cluster

cluster-init: ## Initialize Terraform (run once)
	cd $(TERRAFORM_DIR) && terraform init

cluster-plan: ## Plan cluster changes
	cd $(TERRAFORM_DIR) && terraform plan

cluster-apply: ## Provision or update the Hetzner k3s cluster
	cd $(TERRAFORM_DIR) && terraform apply

cluster-destroy: ## Destroy the cluster (DESTRUCTIVE)
	cd $(TERRAFORM_DIR) && terraform destroy

kubeconfig: ## Export kubeconfig from Terraform output
	cd $(TERRAFORM_DIR) && terraform output -raw kubeconfig > ../kubeconfig
	@echo "Kubeconfig written to ./kubeconfig"
	@echo "Run: export KUBECONFIG=\$$(pwd)/kubeconfig"

## Flux

flux-bootstrap: ## Bootstrap Flux onto the cluster (requires GITHUB_TOKEN env var)
	flux bootstrap github \
		--owner=$(GITHUB_USER) \
		--repository=$(GITHUB_REPO) \
		--branch=main \
		--path=k8s/clusters/canopy \
		--personal

flux-status: ## Show status of all Flux kustomizations
	flux get kustomizations --watch

flux-reconcile: ## Force reconcile everything now
	flux reconcile kustomization flux-system --with-source

## Observability

grafana-port-forward: ## Port-forward Grafana to localhost:3000
	kubectl port-forward svc/kube-prometheus-stack-grafana -n monitoring 3000:80

grafana-password: ## Get Grafana admin password
	kubectl -n monitoring get secret kube-prometheus-stack-grafana -o jsonpath="{.data.admin-password}" | base64 -d && echo
