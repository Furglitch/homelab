resource "proxmox_lxc" "download" {
  depends_on = [
    proxmox_virtual_environment_download_file.template_debian_13
  ]
  ssh_public_keys = file(var.ssh_key_public)

  hostname    = "download"
  vmid        = 105
  target_node = var.pve_host_node
  ostemplate  = "${var.image_template_prefix}${var.image_lxc_debian_13_file}"
  tags        = "lxc;docker;utility;vpn;download"
  password    = var.user_password

  start        = var.vm_boot_start
  onboot       = var.vm_boot_start_onboot
  unprivileged = var.lxc_unprivileged

  cores  = 4
  memory = 4096
  swap   = var.hw_memory_swap

  features {
    fuse    = true
    nesting = true
    keyctl  = true
    mount   = "ext4;nfs;cifs"
  }

  rootfs {
    storage = var.storage_container
    size    = "128G"
  }

  network {
    name   = var.network_name
    bridge = var.network_bridge
    ip     = "${var.network_ip_prefix}105/${var.network_cidr}"
    gw     = var.network_gateway
    ip6    = var.network_ipv6_type
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      ostemplate,
      password,
      ssh_public_keys,
      rootfs[0].storage,
    ]
  }
}

resource "null_resource" "enable_tun" {
  depends_on = [
    proxmox_lxc.download,
  ]

  triggers = {
    lxc_id         = "105"
    config_version = "1"
  }

  provisioner "local-exec" {
    command = <<-EOT
      ssh -o StrictHostKeyChecking=no \
        root@${var.pve_host_ip} bash <<'ENDSSH'

      grep -qxF 'lxc.cgroup2.devices.allow: c 10:200 rwm' /etc/pve/lxc/105.conf || \
        echo 'lxc.cgroup2.devices.allow: c 10:200 rwm' >> /etc/pve/lxc/105.conf

      grep -qxF 'lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file' /etc/pve/lxc/105.conf || \
        echo 'lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file' >> /etc/pve/lxc/105.conf

      pct reboot 105 || pct start 105
ENDSSH
    EOT
  }
}