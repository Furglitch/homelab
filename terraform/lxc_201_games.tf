resource "proxmox_lxc" "gaming" {
  depends_on      = [proxmox_virtual_environment_download_file.template_debian_13]
  ssh_public_keys = file(var.ssh_key_public)

  hostname    = "calagopus"
  vmid        = 201
  target_node = "pve2"
  ostemplate  = "${var.image_template_prefix}${var.image_lxc_debian_13_file}"
  tags        = "lxc;docker;gaming"
  password    = var.user_password

  start        = var.vm_boot_start
  onboot       = var.vm_boot_start_onboot
  unprivileged = var.lxc_unprivileged

  cores  = 14
  memory = 24576
  swap   = var.hw_memory_swap

  rootfs {
    storage = var.storage_container
    size    = "128G"
  }

  mountpoint {
    key     = "0"
    slot    = 0
    mp      = "/nfs/media"
    storage = "/share/truenas/media"
    volume  = "/share/truenas/media"
  }

  mountpoint {
    key     = "1"
    slot    = 1
    mp      = "/mnt/store"
    storage = "store"
    size    = "896G"
  }

  features {
    fuse    = true
    nesting = true
    keyctl  = true
    mount   = "ext4;nfs;cifs"
  }

  network {
    name   = var.network_name
    bridge = var.network_bridge
    ip     = "${var.network_ip_prefix}201/${var.network_cidr}"
    gw     = var.network_gateway
    ip6    = var.network_ipv6_type
  }

  lifecycle {
    ignore_changes = [
      ostemplate,
      password,
      ssh_public_keys,
      rootfs[0].storage,
      mountpoint[0],
    ]
  }
}
