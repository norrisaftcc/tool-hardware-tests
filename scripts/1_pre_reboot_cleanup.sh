#!/bin/bash
# Pre-reboot NVIDIA driver cleanup script
# This removes the current 575.64.03 driver and prepares for 575.51.02 installation

set -e

echo "========================================"
echo "NVIDIA Driver Pre-Reboot Cleanup Script"
echo "========================================"
echo ""
echo "This script will:"
echo "1. Remove current NVIDIA 575.64.03 driver"
echo "2. Blacklist nouveau driver"
echo "3. Prepare system for new driver installation"
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."

# Store current driver info for logging
echo ""
echo "Current driver status:"
nvidia-smi | head -5 || echo "nvidia-smi not available"

# Remove all NVIDIA packages
echo ""
echo "Removing NVIDIA packages..."
sudo apt remove --purge 'nvidia-*' -y
sudo apt autoremove -y

# Remove DKMS modules
echo ""
echo "Removing DKMS modules..."
sudo dkms status | grep nvidia | awk '{print $1"/"$2}' | while read module; do
    echo "Removing DKMS module: $module"
    sudo dkms remove "$module" --all || true
done

# Clean up config files
echo ""
echo "Cleaning up configuration files..."
sudo rm -rf /etc/X11/xorg.conf.d/90-nvidia*
sudo rm -rf /etc/modprobe.d/nvidia*

# Ensure kernel headers are installed
echo ""
echo "Installing kernel headers and build tools..."
sudo apt update
sudo apt install -y linux-headers-$(uname -r) build-essential pkg-config libglvnd-dev

# Blacklist nouveau driver
echo ""
echo "Blacklisting nouveau driver..."
cat << EOF | sudo tee /etc/modprobe.d/blacklist-nouveau.conf
blacklist nouveau
options nouveau modeset=0
EOF

# Update initramfs
echo ""
echo "Updating initramfs..."
sudo update-initramfs -u

# Copy driver installer to safe location
echo ""
echo "Ensuring driver installer is in safe location..."
if [ -f "/tmp/NVIDIA-Linux-x86_64-575.51.02.run" ]; then
    sudo cp /tmp/NVIDIA-Linux-x86_64-575.51.02.run /root/
    sudo chmod +x /root/NVIDIA-Linux-x86_64-575.51.02.run
    echo "Driver installer copied to /root/"
else
    echo "WARNING: Driver installer not found in /tmp/"
    echo "Please ensure /root/NVIDIA-Linux-x86_64-575.51.02.run exists before running post-reboot script"
fi

# Create marker file
touch ~/.nvidia_driver_change_in_progress

echo ""
echo "========================================"
echo "Pre-reboot cleanup complete!"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. Run: sudo reboot"
echo "2. After reboot, run: ./scripts/2_post_reboot_install.sh"
echo ""
echo "The system will reboot without NVIDIA drivers."
echo "You may see low resolution until the new driver is installed."
echo ""