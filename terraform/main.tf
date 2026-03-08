terraform {
  required_version = ">= 1.5.0"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = ">= 1.43.0"
    }
  }

  # Uncomment to use remote state (recommended for production)
  # backend "s3" {
  #   bucket = "canopy-cloud-tfstate"
  #   key    = "cluster/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "hcloud" {
  token = var.hcloud_token
}

module "kube-hetzner" {
  providers = {
    hcloud = hcloud
  }

  source  = "kube-hetzner/kube-hetzner/hcloud"
  version = ">= 2.0.0"

  hcloud_token = var.hcloud_token
  ssh_public_key  = file(var.ssh_public_key_path)
  ssh_private_key = file(var.ssh_private_key_path)

  network_region = var.network_region

  control_plane_nodepools = [
    {
      name        = "control-plane"
      server_type = "cx22"
      location    = "ash"   # Ashburn, VA — change to nbg1/fsn1/hel1 for EU
      labels      = {}
      taints      = []
      count       = 1       # bump to 3 for HA
    }
  ]

  agent_nodepools = [
    {
      name        = "agents"
      server_type = "cx22"
      location    = "ash"
      labels      = {}
      taints      = []
      count       = 2
    }
  ]

  # Cilium for eBPF networking — better observability than Flannel
  cni_plugin = "cilium"

  # Disable default ingress — we'll use Envoy Gateway
  ingress_controller = "none"

  # Allow cluster autoscaler (optional, useful for keeping costs low)
  autoscaler_nodepools = []

  cluster_name = "canopy"
}
