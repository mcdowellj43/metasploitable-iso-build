# Metasploitable3 Windows 2008 R2 for Proxmox

This guide explains how to build Metasploitable3 Windows 2008 R2 as a disk image that can be imported into Proxmox VE.

## Quick Start

### Prerequisites

- Packer installed (version 1.8+)
- QEMU/KVM installed:
  ```bash
  # On Ubuntu/Debian:
  sudo apt update
  sudo apt install qemu-kvm qemu-utils qemu-system-x86

  # Install Packer QEMU plugin:
  packer plugins install github.com/hashicorp/qemu
  ```
- At least 65GB free disk space
- 4GB RAM available for the build VM
- Internet connection for downloading Windows ISO and updates

### Build Process

1. **Simple build (using QEMU for Proxmox compatibility):**
   ```bash
   ./build-proxmox.sh
   ```

2. **Build with custom variables:**
   ```bash
   packer build -var-file=proxmox-vars.json ./packer/templates/windows_2008_r2_qemu_proxmox.json
   ```

## Import into Proxmox

After the build completes, you'll have a QCOW2 file ready for Proxmox. To import it:

### Method 1: Command Line Import

1. **Copy to Proxmox host:**
   ```bash
   scp packer/builds/metasploitable3-win2k8-proxmox.qcow2 root@proxmox-host:/tmp/
   ```

2. **Import the disk on Proxmox host:**
   ```bash
   # Create a new VM first (or use existing VM ID)
   qm create 999 --name metasploitable3-win2k8 --memory 4096 --cores 2 --net0 virtio,bridge=vmbr0

   # Import the disk
   qm importdisk 999 /tmp/metasploitable3-win2k8-proxmox.qcow2 local-lvm

   # Attach the disk to the VM
   qm set 999 --scsihw virtio-scsi-pci --scsi0 local-lvm:vm-999-disk-0

   # Set boot disk
   qm set 999 --boot c --bootdisk scsi0

   # Add IDE CD-ROM
   qm set 999 --ide2 local:cloudinit
   ```

### Method 2: Web Interface Import

1. Upload the QCOW2 file to Proxmox storage
2. Create a new VM with these specifications:
   - OS: Microsoft Windows
   - Memory: 4096 MB
   - Processors: 2 cores
   - Hard Disk: Import the uploaded QCOW2 file
   - Network: VirtIO (paravirtualized)

## VM Configuration

### Recommended Settings

- **Memory:** 4096 MB (minimum)
- **CPU:** 2 cores
- **Disk:** SCSI with VirtIO-SCSI controller
- **Network:** VirtIO
- **Display:** SPICE or VNC

### Default Credentials

- **Username:** vagrant
- **Password:** vagrant

### Network Configuration

The VM is configured to use DHCP by default. Assign a static IP if needed through Windows network settings.

## Installed Vulnerable Services

The Metasploitable3 Windows image includes numerous intentionally vulnerable services for penetration testing:

- IIS Web Server with vulnerable applications
- FTP Server
- SNMP Service
- SMB/CIFS shares
- Various vulnerable web applications (Jenkins, Glassfish, etc.)
- Backdoors and weak configurations

**⚠️ Security Warning:** This VM contains intentional vulnerabilities. Only use in isolated lab environments.

## Troubleshooting

### Build Issues

1. **KVM not available:**
   - The build will work without KVM but will be significantly slower
   - Ensure your host supports virtualization and it's enabled in BIOS

2. **Disk space:**
   - Ensure at least 65GB free space in your temp directory
   - Use `TMPDIR=/path/to/large/disk ./build-proxmox.sh` if needed

3. **Memory issues:**
   - Reduce VM memory in the Packer template if your host has limited RAM
   - Minimum 2GB required for Windows installation

### Import Issues

1. **Disk format not supported:**
   - Ensure you're using a recent version of Proxmox (6.0+)
   - Convert to other formats if needed: `qemu-img convert -f qcow2 -O raw input.qcow2 output.img`

2. **Boot issues:**
   - Ensure UEFI is disabled (use SeaBIOS)
   - Check that the disk is properly attached and set as boot disk

## Building with Direct Proxmox Integration

If you want to build directly on Proxmox (experimental), you can use the `proxmox-iso` builder:

1. Configure `proxmox-vars.json` with your Proxmox details
2. Run: `packer build -var-file=proxmox-vars.json --only=proxmox-iso ./packer/templates/windows_2008_r2_proxmox.json`

Note: This requires proper API access and may have additional setup requirements.

## Support

For issues specific to Metasploitable3, check the [main repository](https://github.com/rapid7/metasploitable3).

For Proxmox-specific issues, consult the [Proxmox documentation](https://pve.proxmox.com/wiki/Main_Page).