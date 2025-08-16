# NVIDIA Driver Change Process - RTX 5060 Ti

## Current Status
- **Current Driver**: 575.64.03 (problematic for RTX 5060 Ti on Linux)
- **Target Driver**: 575.51.02 (reported to work better)
- **Driver Downloaded**: ✅ `/tmp/NVIDIA-Linux-x86_64-575.51.02.run`
- **Scripts Ready**: ✅ All scripts in `scripts/` directory

## ⚠️ CRITICAL ISSUE FOUND
**PCIe running at Gen 1 instead of Gen 5** - This is causing severe performance bottleneck!
- GitHub Issue: #2
- Must be fixed in BIOS after driver change

## Step-by-Step Instructions

### Phase 1: Pre-Reboot (Do this now)
```bash
# Run the pre-reboot cleanup script
cd /home/richard/Documents/dev/github/tool-hardware-tests
sudo ./scripts/1_pre_reboot_cleanup.sh
```

This will:
- Remove current NVIDIA drivers
- Blacklist nouveau
- Copy installer to /root/
- Prepare system for new driver

### Phase 2: Reboot
```bash
sudo reboot
```

**Note**: System will boot without NVIDIA drivers (low resolution is normal)

### Phase 3: Post-Reboot Installation
```bash
# After reboot, navigate back to the project
cd /home/richard/Documents/dev/github/tool-hardware-tests

# Run the installation script
sudo ./scripts/2_post_reboot_install.sh
```

This will:
- Stop display manager
- Install NVIDIA 575.51.02 driver
- Restart display manager
- Show initial verification

### Phase 4: Verification
```bash
# Run the verification script
./scripts/3_verify_and_benchmark.sh
```

This will check:
- Driver version (should be 575.51.02)
- PCIe generation status
- Power limits
- Overall GPU health

## Expected Results

### Before (Current Issues)
- Driver: 575.64.03
- PCIe: Gen 1 (severe bottleneck)
- Benchmark: ~8,400 points

### After (Expected)
- Driver: 575.51.02 ✅
- PCIe: Still Gen 1 (needs BIOS fix) ⚠️
- Benchmark: Slight improvement, but PCIe fix needed for full performance

### Target (After BIOS Fix)
- Driver: 575.51.02
- PCIe: Gen 4/5 x16
- Benchmark: 10,500-11,500 points

## If Something Goes Wrong

### Rollback Option 1: Uninstall
```bash
sudo /root/NVIDIA-Linux-x86_64-575.51.02.run --uninstall
```

### Rollback Option 2: Reinstall Ubuntu Drivers
```bash
sudo apt update
sudo apt install nvidia-driver-575
```

### Recovery Mode
If system won't boot:
1. Boot to recovery mode (hold Shift during boot)
2. Choose "root" option
3. Run uninstall command above
4. Reboot

## Files Created
- `docs/driver_change_log.md` - Change tracking
- `docs/driver_install_instructions.md` - Detailed instructions
- `docs/rtx_5060ti_diagnosis.md` - Original diagnosis
- `scripts/1_pre_reboot_cleanup.sh` - Pre-reboot script
- `scripts/2_post_reboot_install.sh` - Post-reboot script
- `scripts/3_verify_and_benchmark.sh` - Verification script

## Next Actions After Driver Change
1. Fix PCIe Gen 1 issue in BIOS (see Issue #2)
2. Run Unigine Superposition benchmark
3. Compare results with expected values
4. Update GitHub issue with results