#!/bin/bash
# Post-reboot NVIDIA driver installation script
# This installs the NVIDIA 575.51.02 driver

set -e

echo "========================================="
echo "NVIDIA Driver Post-Reboot Install Script"
echo "========================================="
echo ""
echo "This script will install NVIDIA driver 575.51.02"
echo ""

# Check if we're in the right state
if [ ! -f ~/.nvidia_driver_change_in_progress ]; then
    echo "WARNING: Pre-reboot script marker not found."
    echo "Have you run the pre-reboot cleanup script?"
    read -p "Continue anyway? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Check for driver installer
INSTALLER="/root/NVIDIA-Linux-x86_64-575.51.02.run"
if [ ! -f "$INSTALLER" ]; then
    INSTALLER="/tmp/NVIDIA-Linux-x86_64-575.51.02.run"
    if [ ! -f "$INSTALLER" ]; then
        echo "ERROR: Driver installer not found!"
        echo "Expected at: /root/NVIDIA-Linux-x86_64-575.51.02.run or /tmp/"
        exit 1
    fi
fi

echo "Found installer at: $INSTALLER"
echo ""
read -p "Press Enter to begin installation or Ctrl+C to cancel..."

# Stop display manager
echo ""
echo "Stopping display manager..."
echo "NOTE: The screen may go black. Switch to TTY (Ctrl+Alt+F3) if needed."
echo ""
read -p "Press Enter when ready..."

sudo systemctl stop lightdm || sudo systemctl stop gdm3 || sudo systemctl stop sddm || true

# Kill any remaining X processes
echo "Ensuring X is fully stopped..."
sudo pkill -9 Xorg || true
sleep 2

# Run the installer
echo ""
echo "Running NVIDIA installer..."
echo "Please follow the prompts:"
echo "- Accept the license"
echo "- YES to register with DKMS"
echo "- YES to install 32-bit compatibility libraries"
echo "- YES to run nvidia-xconfig (if asked)"
echo ""

sudo $INSTALLER --dkms --no-opengl-files || sudo $INSTALLER --dkms

# Start display manager
echo ""
echo "Starting display manager..."
sudo systemctl start lightdm || sudo systemctl start gdm3 || sudo systemctl start sddm

# Clean up marker
rm -f ~/.nvidia_driver_change_in_progress

echo ""
echo "========================================="
echo "Installation complete!"
echo "========================================="
echo ""
echo "Running verification..."
echo ""

# Verify installation
if command -v nvidia-smi &> /dev/null; then
    nvidia-smi | head -10
    echo ""
    echo "PCIe Status:"
    nvidia-smi -a | grep -A 2 "PCIe Generation" || true
else
    echo "WARNING: nvidia-smi not found. You may need to reboot again."
fi

echo ""
echo "Next steps:"
echo "1. If display looks correct, installation was successful"
echo "2. Run Unigine Superposition benchmark to test performance"
echo "3. Check PCIe generation status (should ideally be Gen 4 or 5, not Gen 1)"
echo ""
echo "If you encounter issues:"
echo "- Reboot and try again"
echo "- Or run: sudo $INSTALLER --uninstall"
echo ""