# Tailscale subnet router + exit node.
#
# Uses the bpg provider (not Telmate like the other LXCs) because Telmate's
# proxmox_lxc can't pass /dev/net/tun through, which kernel-mode Tailscale
# needs. Device passthrough is root@pam-only, hence the bpg_root alias.
# No Docker here on purpose: Docker sets the iptables FORWARD policy to DROP,
# which breaks subnet routing.
resource "proxmox_virtual_environment_container" "tailscale" {
  provider = proxmox-bpg.bpg_root

  vm_id       = 121
  node_name   = var.pve_host_node
  tags        = ["lxc", "network", "tailscale"]
  description = "Tailscale subnet router + exit node"

  started       = var.vm_boot_start
  start_on_boot = var.vm_boot_start_onboot
  unprivileged  = var.lxc_unprivileged

  # Start before everything else so remote access comes up first.
  startup {
    order = 1
  }

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
    swap      = var.hw_memory_swap
  }

  disk {
    datastore_id = var.storage_container
    size         = 4
  }

  features {
    nesting = true
  }

  device_passthrough {
    path = "/dev/net/tun"
  }

  operating_system {
    template_file_id = proxmox_virtual_environment_download_file.template_debian_13.id
    type             = "debian"
  }

  initialization {
    hostname = "tailscale"

    ip_config {
      ipv4 {
        address = "${var.network_ip_prefix}121/${var.network_cidr}"
        gateway = var.network_gateway
      }
      ipv6 {
        address = var.network_ipv6_type
      }
    }

    user_account {
      keys     = [trimspace(file(pathexpand(var.ssh_key_public)))]
      password = var.user_password
    }
  }

  network_interface {
    name   = var.network_name
    bridge = var.network_bridge
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      operating_system[0].template_file_id,
      initialization[0].user_account,
      disk[0].datastore_id,
    ]
  }
}
