# Build Requirements and Limitations

## Current Environment: WSL2 Ubuntu 22.04

### Issues Identified:
1. **No sudo access** - Cannot install QEMU/KVM packages
2. **WSL limitations** - Nested virtualization may not work optimally
3. **Missing QEMU** - Required for building QCOW2 images

### Recommended Build Environment:

To successfully build the Metasploitable3 image for Proxmox, you need:

1. **Native Linux system** (not WSL) with:
   - Ubuntu 20.04+ or equivalent
   - Sudo access for package installation
   - At least 8GB RAM
   - 70GB+ free disk space
   - CPU with virtualization extensions (VT-x/AMD-V)

2. **Required packages:**
   ```bash
   sudo apt update
   sudo apt install qemu-kvm qemu-utils qemu-system-x86 packer
   ```

3. **Packer plugins:**
   ```bash
   packer plugins install github.com/hashicorp/qemu
   ```

### Alternative: Cloud Build

You could also run this build on:
- AWS EC2 instance (m5.large or larger)
- Google Cloud Compute Engine
- Azure VM
- Any cloud provider with nested virtualization support

### Build Command and Output Location

Once you have the proper environment, run:

```bash
cd /path/to/metasploitable3
./build-proxmox.sh
```

**Build Output Location:**
- Main disk image: `packer/builds/metasploitable3-win2k8-proxmox.qcow2`
- Build logs: Console output and packer logs
- Temporary files: `packer/builds/qemu_output/` (cleaned up after build)

**File Size:** Approximately 25-30GB for the final QCOW2 image

**Build Time:** 60-90 minutes depending on system performance and internet speed

### Import to Proxmox

After successful build, transfer the QCOW2 file to your Proxmox host:

```bash
scp packer/builds/metasploitable3-win2k8-proxmox.qcow2 root@your-proxmox-host:/var/lib/vz/images/
```

Then import with:
```bash
qm importdisk 999 /var/lib/vz/images/metasploitable3-win2k8-proxmox.qcow2 local-lvm
```