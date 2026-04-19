terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.103.0"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://192.168.1.27:8006/"
  api_token = "${var.proxmox_api_token_id}=${var.proxmox_api_token_secret}"
  insecure  = true

  ssh {
    agent    = true
    username = "root"
    password = var.proxmox_root_pwd

    node {
      name    = "proxmox"
      address = "192.168.1.27"
    }
  }
}