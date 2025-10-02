#!/bin/bash

# Build script for Metasploitable3 Windows 2008 R2 for Proxmox
# This script creates a QCOW2 disk image that can be imported into Proxmox

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building Metasploitable3 Windows 2008 R2 for Proxmox${NC}"
echo "=============================================="

# Check if packer is installed
if ! command -v packer &> /dev/null; then
    echo -e "${RED}Error: Packer is not installed. Please install Packer first.${NC}"
    exit 1
fi

# Check if KVM is available
if ! lsmod | grep -q kvm; then
    echo -e "${YELLOW}Warning: KVM module not loaded. The build will be slower without hardware acceleration.${NC}"
fi

# Create builds directory if it doesn't exist
mkdir -p packer/builds

# Set environment variables for temporary directory if not set
if [ -z "$TMPDIR" ]; then
    export TMPDIR=/tmp
fi

echo "Using temporary directory: $TMPDIR"

# Check if QEMU is installed
if ! command -v qemu-system-x86_64 &> /dev/null; then
    echo -e "${RED}Error: QEMU is not installed. Please install QEMU first.${NC}"
    echo "On Ubuntu/Debian: sudo apt install qemu-kvm qemu-utils"
    exit 1
fi

# Build the image using QEMU builder (creates QCOW2 directly for Proxmox)
echo -e "${GREEN}Starting Packer build with QEMU...${NC}"
echo "This will create a QCOW2 disk image compatible with Proxmox."
echo "Build time: approximately 60-90 minutes depending on your system."

packer build ./packer/templates/windows_2008_r2_qemu_proxmox.json

if [ $? -eq 0 ]; then
    echo -e "${GREEN}Build completed successfully!${NC}"
    echo ""
    echo "Output files:"
    echo "- QCOW2 disk image: packer/builds/metasploitable3-win2k8-proxmox.qcow2"
    echo ""
    echo "To import into Proxmox:"
    echo "1. Copy the QCOW2 file to your Proxmox host"
    echo "2. Import using: qm importdisk <vmid> metasploitable3-win2k8-proxmox.qcow2 <storage>"
    echo "3. Attach the disk to a VM and configure it"
    echo "4. Set the disk as bootable in VM settings"
    echo ""
    echo "Default credentials:"
    echo "Username: vagrant"
    echo "Password: vagrant"
else
    echo -e "${RED}Build failed. Check the output above for errors.${NC}"
    exit 1
fi