
# 3. Deployment Block
resource "proxmox_virtual_environment_vm" "ubuntu_lab_nodes" {
  count = var.vm_count
  # Names them ubuntu-node-1, ubuntu-node-2, etc.
  name      = "ubuntu-node-${count.index + 1}"
  node_name = "pve"

  #  Terraform to clone the Golden Image built
  clone {
    vm_id = 104
    full  = false
  }

  # Hardware settings for the clones 
  cpu {
    cores = 2
    type  = "host"
  }

  dynamic "disk" {
    for_each = var.extra_disk
    content {
      datastore_id = var.datastore_id
      interface    = "scsi${disk.key + 1}"
      size         = disk.value
    }
  }

  memory {
    dedicated = 2048
  }
  # Network Configuration 
  network_device {
    bridge  = "vmbr2"
    vlan_id = 35
  }

  agent {
    enabled = true
    timeout = "2m" # Gives the VM 2 minutes to boot and start the service
  }

  # 4. Cloud-Init  
  initialization {
    # Creates  dedicated admin user and injects my SSH public key
    user_account {
      username = "lfcs-admin"
      keys     = [var.ssh_public_key]
    }


    # DHCP config
    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "dhcp"

      }
    }
  }
}
