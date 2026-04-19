# Defining local node virtual resources
locals {
  nodes = {
    "k8s-master-01" = { cpu = 2, mem = 1536, id = 101 }
    "k8s-worker-01" = { cpu = 1, mem = 1024, id = 102 }
    "k8s-worker-02" = { cpu = 1, mem = 1024, id = 103 }
  }
}

# Downloading debian vm image
resource "proxmox_download_file" "debian_image" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = "proxmox"

  url                = "https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-genericcloud-amd64.qcow2"
  file_name          = "debian-12.img"
  checksum           = "54bad2c19dca00152bcac794a01d0043f015e7e79e5bfae52ef315a8940f330f"
  checksum_algorithm = "sha256"
}

# Creating snippet file
resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  content_type = "snippets"
  datastore_id = "local"
  node_name    = "proxmox"

  source_raw {
    data      = <<EOF
#cloud-config
users:
  - name: ${var.ci_user}
    groups: sudo
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - ${var.ssh_key}

runcmd:
  - apt-get update
  - apt-get install -y qemu-guest-agent
  - systemctl enable --now qemu-guest-agent
EOF
    file_name = "user-data-k8s.yaml"
  }
}

# Automated cluster creation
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
    timeout = "150s"
  }
}