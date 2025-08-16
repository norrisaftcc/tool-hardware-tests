# NVIDIA Driver Change Log - RTX 5060 Ti

## Date: August 16, 2025

### Pre-Change Status
- **Current Driver**: 575.64.03 (problematic version per documentation)
- **GPU**: NVIDIA GeForce RTX 5060 Ti (16GB VRAM)
- **Power Status**: 8W idle / 180W cap (looks correct)
- **nvidia-smi**: Working (good sign!)
- **PCIe Status**: **CRITICAL ISSUE - Gen 1 (Current) vs Gen 5 (Max)**
  - This is even worse than the Gen 2 x8 mentioned in diagnosis
  - Likely still the primary bottleneck

### Plan
1. Remove current 575.64.03 driver
2. Install recommended 575.51.02 driver
3. Verify installation and performance

### Expected Outcomes
- Better Linux compatibility per Phoronix and eGPU.io reports
- Potential performance improvement (though PCIe Gen 1 will still bottleneck)
- More stable power management

### Commands to Execute
```bash
# Remove current driver
sudo apt remove --purge 'nvidia-*'
sudo apt autoremove

# Download working driver
wget https://us.download.nvidia.com/XFree86/Linux-x86_64/575.51.02/NVIDIA-Linux-x86_64-575.51.02.run

# Install new driver
chmod +x NVIDIA-Linux-x86_64-575.51.02.run
sudo ./NVIDIA-Linux-x86_64-575.51.02.run

# Reboot
sudo reboot
```

### Post-Installation Verification
- [ ] nvidia-smi working
- [ ] Correct driver version showing
- [ ] Test Unigine Superposition benchmark
- [ ] Check PCIe generation status

## Notes
- PCIe Gen 1 issue needs urgent attention - this is a 126x bandwidth reduction from Gen 5!
- May need to revisit BIOS settings or check for motherboard/slot issues