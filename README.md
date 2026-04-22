# On-Premise Cloud Environment With Kubernetes Cluster

## Project Description
This project is a case study of an automated Kubernetes cluster operating within a Proxmox environment. It virtualized on-premise server infrastructure, orchestrated and automated with Terraform and Ansible to deliver one-click deployment and configuration experience. My use case utilizes proxmox installed on an old Dell laptop with scarce resources (4 Core intel with 8GB of memory), hence usage of k3s kubernetes instead of k8s with heavier databases. Node sizes are optimized for stable work within this resource-constrained environment, totaling 80% memory usage with full cluster load.

### Architecture
The Kubernetes cluster consists of 1 master and 2 worker nodes, operating inside an on-premise Proxmox virtual environment.

| Node Name | Role | IP Address | Resources |
| :--- | :--- | :--- | :--- |
| **k8s-master-01** | Master | `10.0.0.101` | 2 vCPU, 2,56GB RAM |
| **k8s-worker-01** | Worker | `10.0.0.102` | 1 vCPU, 1,54GB RAM |
| **k8s-worker-02** | Worker | `10.0.0.103` | 1 vCPU, 1,54GB RAM |

![Architecture Diagram](images/architecture_diagram.png)

---

### Tech Stack
* **IaC:** Terraform
* **Hypervisor OS:** Proxmox VE 9.1.1
* **Node OS:** Debian 13 GenericCloud (amd64)
* **Terraform Provider:** `bpg/proxmox` v0.103.0
* **Cluster:** Kubernetes - k3s

---

### Prerequisites and Setup
To ensure a seamless "one-click" deployment, the environment must satisfy the following infrastructure and security requirements:

1. **Proxmox Host Configuration**
* **Hypervisor:** Proxmox VE 9.x installed with an active Linux Bridge (vmbr0).
* **Networking:** IP Forwarding enabled for NAT routing to the nodes. (Command: sysctl -w net.ipv4.ip_forward=1)
* **API Access:** A dedicated IAM User or Role with PVEVMAdmin permissions and an associated API Token.

2. **Local Environment Variables (Stored in ~/.bashrc)**
The project utilizes Terraform Variable Injection via environment variables. Export the following:
```bash
# .bashrc

# PAM user is needed instead of PVE in newer Proxmox releases, such as used 9.1, in order to access datacenter resources and create new VMs
export TF_VAR_proxmox_api_token_id="user@pam!token_id"

export TF_VAR_proxmox_api_token_secret="secret-token"
export TF_VAR_ci_user="user-for-nodes"
export TF_VAR_ssh_key="$(cat ~/.ssh/id_rsa.pub)"
export ANSIBLE_SSH_PASSWORD="password"
```

3. **Security and SSH**
* **Key Pair:** A valid SSH key must exist at ~/.ssh/id_rsa. The public key (id_rsa.pub) is automatically injected into the nodes during the Cloud-Init phase.
* **Automated Auth:** The deployment script uses ssh-agent to handle encrypted keys without manual intervention. (read more at 'Automated Deployment / Usage' section)

---

### Security and Best Practices
To maintain high security standards, this project implements strict credential isolation:

* **No Hardcoded Secrets:** Sensitive data such as Proxmox API tokens, SSH passphrases, and sudo passwords are never stored in the repository.
* **Environmental Injection:** All credentials are dynamically injected into Terraform and Ansible via local environmental variables (e.g., in `~/.bashrc`).
* **SSH Key Authentication:** Node access is restricted to RSA/ED25519 key-based authentication, disabling insecure password logins for administrative tasks.
* **Infrastructure Isolation:** The cluster operates on a dedicated NAT-masked subnet (`10.0.0.0/24`), protecting the nodes from direct external exposure.

---

## Automated Deployment

The entire infrastructure and cluster setup are fully automated. With a single command, the system provisions virtual machines on Proxmox and configures a highly available K3s cluster.

![Deployment Process](images/deploy.png)

### Deployment workflow:
1. **Infrastructure Provisioning:** Terraform creates 3 VMs with dedicated resources.
2. **Cluster Configuration:** Ansible handles system hardening, swap disabling, and K3s installation.
3. **Health Check:** The script verifies node status and connectivity.

### Usage
Clone the repository and run the all-in-one deployment script:

```bash
# Disclaimer: If ssh key is protected with password, below commands (quoted) must be ran first, in order to evaluate password for active CLI session before usage of deployment script.
#eval $(ssh-agent -s)
#ssh-add ~/.ssh/id_rsa

# Deployment commands:
git clone https://github.com/IgorBdz/On-Premise-Cloud-Env-With-Kubernetes-Cluster
cd On-Premise-Cloud-Env-With-Kubernetes-Cluster
chmod 755 deploy.sh
./deploy.sh
```

### Cleanup
To erase created VMs and its configs run:

```bash
terraform destroy -auto-approve
```

### Development Log
19.04.2026
* Hardware and OS: Provisioned bare-metal Proxmox VE 9.1.1 on a spare computer.
* Network Hijacking: Configured wpa_supplicant for headless WiFi connectivity via wlp8s0 at system boot.
* SDN Setup: Established a Linux Bridge (vmbr0) bound to wlp8s0, operating in IP Masquerade (NAT) mode to provide internet access for the 10.0.0.0/24 subnet.
* Auth: Established initial SSH/WebUI access and created local user PEM tokens for non-interactive Terraform connections.
* IaC Foundations: Created project directory and initialized Terraform with the bpg/proxmox provider.
* Initial Deployment: Successfully deployed first nodes using Alpine Linux.

**Troubleshooting:** Encountered Cloud-Init network limitations on Alpine (DNS transient errors blocking QEMU agent installation). Migrated to Debian 12 GenericCloud image. Currently investigating Kernel Panic (Attempted to kill init!) issue during early boot, related to storage controllers (virtio-scsi vs virtio-blk) and CPU emulation types.
- Potential root cause hypothesis:
  - Hardware Abstraction: Possible incompatibility between older kernel and specific CPU instruction passthrough on the legacy Dell hardware.
  - Race condition within the virtio-scsi driver during early mount.

**Fix:** Migrated node image to Debian 13 (Trixie). The updated kernel and modernized cloud-init resolved the initialization sequence issues without further infrastructure changes.

20.04.2026
* Hardware and OS: Resolved kernel panic issues on newly created nodes by upgrading to more cutting edge Debian Cloud Image, ensuring better hardware and cloudinit compatibility
* Network: Positive node network test results, established ssh connections, proxmox now reports that qemu agents are reporting to supervisor. (note: nodes in NAT, provisoning device must have ip routing configurated, enabling proxmox to route packets between local network devices and nodes in NAT.)
* Kubernetes cluster: Ran first ansible playbook installing k3s master and 2 worker nodes, tested load balancing with simple cluster load (web server)

21.04.2026
* Automation: Introduced one-click deployment script
* Testing: Automated cluster availability status test by introducing kubectl get nodes output from master node in deploy.sh script
* Final load tests passed positively
* Completed readme.md
* Completed code cleaning and formating
* Ready to release
---
