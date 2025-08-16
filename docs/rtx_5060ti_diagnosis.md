# RTX 5060 Ti Linux Performance Issues - Troubleshooting Guide

## Problem Summary
**RTX 5060 Ti 16GB severely underperforming on Linux** (Mint 22.1, kernel 6.8.0-71)
- Unigine Superposition 1080P Extreme: **8,397 points** (should be ~10,500-11,500)
- Other cards for comparison: RTX 4070 (~10,500), RTX 3080 Ti (~12,000), AMD GPUs (~14,000)
- Performance deficit: **~25-30% below expected**

## Identified Root Causes

### 1. PCIe Bandwidth Bottleneck (PRIMARY ISSUE)
- **Current**: PCIe Gen 2 x8 (4 GB/s bandwidth)
- **Should be**: PCIe Gen 4/5 x16 (64-126 GB/s bandwidth)
- **Impact**: 31x less bandwidth than optimal

### 2. Linux Driver Problems
- RTX 5060 Ti has known Linux driver issues with "artificially low" gaming performance
- Driver 575.64.03 has compatibility problems
- Only specific driver versions work properly: 575.51.02 or 570.169+

### 3. Power Management Issues
- Card may be stuck at 35-50W instead of 180W TGP
- `nvidia-smi` command not functioning properly
- Power limits not being applied correctly

## Solutions & Steps

### Step 1: Fix PCIe Configuration (CRITICAL)
**Enter BIOS and adjust:**
- Set PCIe Generation to Gen 5/Gen 4/Auto (NOT Gen 2)
- Set PCIe Link Width to x16 (NOT x8)
- Disable PCIe Power Management/ASPM
- Enable Above 4G Decoding
- Enable Resizable BAR
- Ensure GPU is in top PCIe x16 slot (closest to CPU)

**Verify with:**
```bash
sudo lspci -vv | grep -A5 "VGA\|3D" | grep LnkSta
# Should show: Speed 16GT/s or higher, Width x16
```

### Step 2: Install Correct Driver
**Remove current driver and install working version:**
```bash
# Remove problematic driver
sudo apt remove --purge 'nvidia-*'

# Install working 575.51.02 driver
wget https://us.download.nvidia.com/XFree86/Linux-x86_64/575.51.02/NVIDIA-Linux-x86_64-575.51.02.run
chmod +x NVIDIA-Linux-x86_64-575.51.02.run
sudo ./NVIDIA-Linux-x86_64-575.51.02.run

# Alternative: Try 570.169 branch if available
```

### Step 3: Force Maximum Performance
```bash
# Set CPU governor to performance
echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor

# Force GPU high performance mode
nvidia-settings -a "[gpu:0]/GpuPowerMizerMode=1"
```

### Step 4: Create Persistent Power Settings
Create `/etc/systemd/system/nvidia-power-limit.service`:
```ini
[Unit]
Description=Set NVIDIA GPU Power Limit
After=nvidia-persistenced.service

[Service]
Type=oneshot
ExecStart=/usr/bin/nvidia-smi -pm 1
ExecStart=/usr/bin/nvidia-smi -pl 180

[Install]
WantedBy=multi-user.target
```

Enable with:
```bash
sudo systemctl enable nvidia-power-limit.service
```

## Relevant Documentation & Reports

### Linux Driver Issues
- **Phoronix**: ["RTX 5060 Ti gaming performance was artificially low" on early Linux drivers](https://www.phoronix.com/review/nvidia-rtx-5060-ti-linux-cuda)
- **eGPU.io Forum**: [RTX 5060 Ti performance issues, only 575.51.02 driver works properly](https://egpu.io/forums/thunderbolt-linux-setup/poor-performance-rtx-5060-ti-fedora-42-kde-wayland/)
- **Linux Mint Forum**: [Driver compatibility issues with RTX 5060](https://forums.linuxmint.com/viewtopic.php?t=448173)

### Power Management Problems
- **NVIDIA Forums**: [RTX 5060 power stuck at 50W instead of 115W](https://forums.developer.nvidia.com/t/rtx5060-power-limit-stuck-on-50w-with-nvidia-open-driver-575-57-08-on-ubuntu-25-04/337930)
- **Ask Ubuntu**: [PCIe slot power limitation causing 45W cap](https://askubuntu.com/questions/1474679/nvidia-enforced-power-limit-stuck-to-45w)

### Expected Performance Benchmarks
- **Tom's Hardware**: [RTX 5060 Ti review and benchmarks](https://www.tomshardware.com/pc-components/gpus/nvidia-geforce-rtx-5060-ti-16gb-review/5)
- **HotHardware**: [RTX 5060 Ti performance metrics](https://hothardware.com/reviews/msi-and-pny-geforce-rtx-5060-ti-review?page=2)
- **GamersNexus**: [RTX 5060 Ti comprehensive testing](https://gamersnexus.net/gpus/more-marketing-bs-nvidia-geforce-rtx-5060-ti-review-benchmarks-vs-gtx-1060-4060-ti-more)

## Current Status
- System: Linux Mint 22.1, Kernel 6.8.0-71-generic
- Driver: NVIDIA 575.64.03 (problematic version)
- OpenGL: 4.6
- PCIe Status: Gen 2 x8 (needs fixing)
- Power Draw: Unknown (nvidia-smi not working)

## Alternative Solution
If Linux driver issues persist, consider:
- Dual-boot Windows for gaming until NVIDIA improves Linux support
- Wait for driver updates (570.169+ or newer 575 releases)
- Monitor [NVIDIA Linux Forums](https://forums.developer.nvidia.com/) for updates

## Community Discussion
This issue is being actively discussed in various forums as the RTX 5060 Ti is very new (launched April 2025). Many Linux users are experiencing similar problems with early driver support.

---
*Last updated: August 2025*
