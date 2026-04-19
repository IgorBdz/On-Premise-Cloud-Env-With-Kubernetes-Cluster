variable "proxmox_api_url" {
  type        = string
  description = "URL to Proxmox API"
  default     = "https://192.168.1.27:8006/"
}

variable "proxmox_api_token_id" {
  type        = string
  description = "API token ID - env var, from local user .bashrc"
}

variable "proxmox_api_token_secret" {
  type        = string
  description = "Secret token - env var, from local user .bashrc"
  sensitive   = true
}

variable "proxmox_root_pwd" {
  type      = string
  sensitive = true
}

variable "ci_user" {
  type        = string
  description = "Username for new VMs created with Terraform"
}


variable "ssh_key" {
  type        = string
  description = "Public users SSH key for loging in to VMs created with Terraform"
  sensitive   = true
}
