# ==========================================
# 1. Defining VMs resources, image and config
# ==========================================
locals {
  nodes = {
    "k8s-master-01" = { cpu = 2, mem = 3084, id = 101 }
    "k8s-worker-01" = { cpu = 1, mem = 1536, id = 102 }
    "k8s-worker-02" = { cpu = 1, mem = 1536, id = 103 }
  }
}

# Downloading debian VM image
resource "proxmox_download_file" "debian_image" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = "proxmox"

  url                = "https://cloud.debian.org/images/cloud/trixie/20260413-2447/debian-13-generic-amd64-20260413-2447.qcow2"
  file_name          = "debian-13.img"
  checksum           = "788a0fdf19654e36209f41ac47c18e3a5dd8a3b53a8d4ed57add897f9c8eba3b"
  checksum_algorithm = "sha256"
}

# Creating snippet file
resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "proxmox"

  source_raw {
    data      = <<EOF

# cloud-config (user definition), SSH key injection
users:
  - name: ${var.ci_user}
    groups: sudo
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ${var.ssh_key}

# Installing QEMU agent for Proxmox provisioning
runcmd:
  - apt-get update
  - apt-get install -y qemu-guest-agent
  - systemctl enable --now qemu-guest-agent
EOF
    file_name = "user-data-k8s.yaml"
  }
}

# ==========================================
# Creating VMs using set definitions
# ==========================================

resource "proxmox_virtual_environment_vm" "k8s_nodes" {
  for_each = local.nodes

  name      = each.key
  vm_id     = each.value.id
  node_name = "proxmox"
  tags      = ["kubernetes", "automated"]

  stop_on_destroy = true

  cpu {
    cores = each.value.cpu
    type  = "kvm64"
  }

  memory {
    dedicated = each.value.mem
  }

  network_device {
    bridge = "vmbr0"
  }

  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_download_file.debian_image.id
    interface    = "scsi0"
    size         = 20
  }

  boot_order = ["scsi0"]

  initialization {
    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config.id

    dns {
      servers = ["8.8.8.8", "1.1.1.1"]
    }

    ip_config {
      ipv4 {
        address = "10.0.0.${each.value.id}/24"
        gateway = "10.0.0.1"
      }
    }
  }

  agent {
    enabled = true
    timeout = "160s"
  }
}