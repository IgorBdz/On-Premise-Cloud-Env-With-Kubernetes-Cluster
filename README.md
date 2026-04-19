> ⚠️ **Note:** This project is under active development and is not yet finished.

# On-Premise Cloud Environment With Kubernetes Cluster

## Project Description
This project is a case study of an automated Kubernetes cluster operating within a Proxmox environment. It simulates an on-premise server infrastructure, orchestrated and automated with Terraform to deliver a one-click deployment and configuration experience.

### Architecture
The Kubernetes cluster consists of 1 master and 2 worker nodes, operating inside an on-premise Proxmox virtual environment.

| Node Name | Role | IP Address | Resources |
| :--- | :--- | :--- | :--- |
| **k8s-master-01** | Control Plane | `10.0.0.101` | 2 vCPU, 1.5GB RAM |
| **k8s-worker-01** | Worker | `10.0.0.102` | 1 vCPU, 1GB RAM |
| **k8s-worker-02** | Worker | `10.0.0.103` | 1 vCPU, 1GB RAM |

![Architecture Diagram](images/architecture_diagram.png)

---

### Tech Stack
* **IaC:** Terraform
* **Hypervisor OS:** Proxmox VE 9.1.1
* **Node OS:** Debian 12 GenericCloud (amd64) / Alpine Linux
* **Terraform Provider:** `bpg/proxmox` v0.103.0 

---

### Prerequisites
* **Proxmox server** with configured network, user, and WebUI access.
* **Kernel Config:** `net.ipv4.ip_forward=1` enabled on the Proxmox host to allow NAT routing.
* **Terraform** installed on the deployer machine.
* **SSH key pair** located at `~/.ssh/id_rsa` (public key `id_rsa.pub` will be used).
* **API Tokens:** Public and private tokens exported as environmental variables (e.g., in `~/.bashrc`):
  - export TF_VAR_proxmox_api_token_id="user@pam!token_id"
  - export TF_VAR_proxmox_api_token_secret="secret-token"

---

### Development Log
16-19.04.2026
* Hardware & OS: Provisioned bare-metal Proxmox VE 9.1.1 on a spare computer.
* Network Hijacking: Configured wpa_supplicant for headless WiFi connectivity via wlp8s0 at system boot.
* SDN Setup: Established a Linux Bridge (vmbr0) bound to wlp8s0, operating in IP Masquerade (NAT) mode to provide internet access for the 10.0.0.0/24 subnet.
* Auth: Established initial SSH/WebUI access and created local user PEM tokens for non-interactive Terraform connections.
* IaC Foundations: Created project directory and initialized Terraform with the bpg/proxmox provider.
* Initial Deployment: Successfully deployed first nodes using Alpine Linux.

Troubleshooting: Encountered Cloud-Init network limitations on Alpine (DNS transient errors blocking QEMU agent installation). Migrated to Debian 12 GenericCloud image. Currently investigating a Kernel Panic (Attempted to kill init!) issue during early boot, related to storage controllers (virtio-scsi vs virtio-blk) and CPU emulation types.

---

### Next Steps / To-Do
* Resolve Debian Kernel Panic / Storage driver compatibility on Proxmox.
* Verify successful Cloud-Init execution and network packet routing via vmbr0.
* Introduce Ansible to automate Kubernetes cluster bootstrapping once VMs are fully stable.