terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "3.0.2-rc10"
    }
    proxmox-bpg = {
      source  = "bpg/proxmox"
      version = "0.119.0"
    }
  }
}

provider "proxmox" {
  pm_user         = var.user_root
  pm_password     = var.user_root_password
  pm_api_url      = var.pve_api_url
  pm_tls_insecure = var.pve_api_tls_insecure
}

provider "proxmox-bpg" {
  alias     = "bpg"
  endpoint  = var.pve_api_url
  api_token = "${var.pve_api_token_id}=${var.pve_api_token_secret}"
  insecure  = var.pve_api_tls_insecure

  ssh {
    agent       = true
    username    = "root"
    private_key = file(pathexpand(var.ssh_key_private))
    password    = var.user_root_password
  }
}

# Same as above, but node-scoped API calls run as root@pam (ticket minted over
# SSH). Needed for root-only operations such as LXC device passthrough, which
# Proxmox refuses for API tokens. Only use this alias where that's required.
provider "proxmox-bpg" {
  alias     = "bpg_root"
  endpoint  = var.pve_api_url
  api_token = "${var.pve_api_token_id}=${var.pve_api_token_secret}"
  insecure  = var.pve_api_tls_insecure

  ssh {
    agent       = true
    username    = "root"
    private_key = file(pathexpand(var.ssh_key_private))
    password    = var.user_root_password
    root_ticket = true
  }
}