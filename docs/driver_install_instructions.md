# NVIDIA Driver 575.51.02 Installation Instructions

## Pre-Installation Checklist
- [x] Driver downloaded to `/tmp/NVIDIA-Linux-x86_64-575.51.02.run`
- [ ] Save all work (system may need to restart X server)
- [ ] Close all GPU-intensive applications

## Installation Steps

### Step 1: Remove Current Driver
```bash
# Remove all NVIDIA packages
sudo apt remove --purge 'nvidia-*'
sudo apt autoremove

# Remove any DKMS modules
sudo dkms status | grep nvidia | awk '{print $1"/"$2}' | xargs -I {} sudo dkms remove {} --all

# Clean up
sudo rm -rf /etc/X11/xorg.conf.d/90-nvidia*
```

### Step 2: Prepare for Installation
```bash
# Ensure kernel headers are installed
sudo apt install linux-headers-$(uname -r) build-essential

# Blacklist nouveau driver (if not already done)
echo "blacklist nouveau" | sudo tee /etc/modprobe.d/blacklist-nouveau.conf
echo "options nouveau modeset=0" | sudo tee -a /etc/modprobe.d/blacklist-nouveau.conf
sudo update-initramfs -u
```

### Step 3: Install New Driver
```bash
# Make installer executable
chmod +x /tmp/NVIDIA-Linux-x86_64-575.51.02.run

# Stop display manager (choose appropriate one)
sudo systemctl stop lightdm  # For Linux Mint default

# Run installer
sudo /tmp/NVIDIA-Linux-x86_64-575.51.02.run

# Follow prompts:
# - Accept license
# - Yes to DKMS registration
# - Yes to 32-bit compatibility libraries
# - Yes to run nvidia-xconfig (if prompted)
```

### Step 4: Post-Installation
```bash
# Restart display manager
sudo systemctl start lightdm

# Or reboot for clean start
sudo reboot
```

## Verification After Reboot
```bash
# Check driver version
nvidia-smi

# Should show: Driver Version: 575.51.02

# Check PCIe status
nvidia-smi -a | grep -A 2 "PCIe Generation"

# Run benchmark
# Navigate to Unigine Superposition and run 1080P Extreme test
```

## Rollback Instructions (if needed)
```bash
# If issues occur, boot to recovery mode and:
sudo /tmp/NVIDIA-Linux-x86_64-575.51.02.run --uninstall

# Then reinstall Ubuntu repository drivers:
sudo apt install nvidia-driver-575
```

## Notes
- The 575.51.02 driver has been reported to work better with RTX 5060 Ti on Linux
- This is a manual installation outside of apt package management
- Future updates will need to be done manually unless switching back to repository drivers