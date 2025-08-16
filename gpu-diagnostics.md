# GPU Performance Diagnosis - Unigine Superposition 1 FPS Issue

## System Information
- **OS**: Linux Mint 22.1 (Xia)
- **Kernel**: Linux 6.8.0-71-generic
- **Hardware**: 
  - Intel Graphics (Integrated)
  - NVIDIA GPU (PCI ID: 2d04) - Likely RTX 5060 Ti based on colleague input

## Problem
Unigine Superposition benchmark running at 1 FPS

## Root Cause Analysis

### 1. GPU Detection
```bash
$ lspci | grep -E 'VGA|3D|Display'
00:02.0 VGA compatible controller: Intel Corporation Arrow Lake-U [Intel Graphics] (rev 06)
02:00.0 VGA compatible controller: NVIDIA Corporation Device 2d04 (rev a1)
```
✅ Both GPUs detected by system

### 2. Driver Status
```bash
$ lsmod | grep -E 'nvidia|nouveau'
nouveau              3096576  0
```
❌ Using nouveau open-source driver instead of proprietary NVIDIA driver

```bash
$ nvidia-smi
nvidia-smi: command not found
```
❌ NVIDIA proprietary driver not installed

### 3. OpenGL Rendering
```bash
$ glxinfo | grep -E 'OpenGL renderer|direct rendering'
direct rendering: Yes
OpenGL renderer string: llvmpipe (LLVM 19.1.1, 256 bits)
```
❌ **CRITICAL**: Using llvmpipe (CPU-based software rendering) instead of GPU

## Solution

### Available Drivers
```bash
$ ubuntu-drivers devices
```
Recommended: `nvidia-driver-575-open`

### Installation Steps (requires sudo)
```bash
# Update and install recommended driver
sudo ubuntu-drivers autoinstall

# Or manually install specific version
sudo apt update
sudo apt install nvidia-driver-575-open

# For hybrid graphics systems, ensure NVIDIA is primary
sudo prime-select nvidia

# Reboot to apply changes
sudo reboot
```

### Post-Installation Verification
```bash
# Check NVIDIA driver is loaded
nvidia-smi

# Verify OpenGL is using NVIDIA
glxinfo | grep "OpenGL renderer"  # Should show NVIDIA, not llvmpipe

# Test with explicit GPU selection
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia ./Unigine_Superposition
```

## Expected Result
After installing proprietary NVIDIA drivers, Unigine Superposition should run at normal FPS (likely 60+ FPS depending on settings) instead of 1 FPS.

## Additional Troubleshooting
If issues persist after driver installation:
- Check BIOS settings for discrete GPU
- Disable Secure Boot if needed for NVIDIA drivers
- Review `dmesg | grep -i nvidia` for driver errors