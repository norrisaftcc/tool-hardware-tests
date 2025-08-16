#!/bin/bash
# Post-installation verification and benchmark script

echo "==========================================="
echo "NVIDIA Driver Verification & Benchmark Tool"
echo "==========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check status
check_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $2"
    else
        echo -e "${RED}✗${NC} $2"
    fi
}

echo "1. DRIVER VERIFICATION"
echo "----------------------"

# Check nvidia-smi
if command -v nvidia-smi &> /dev/null; then
    DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null)
    if [ "$DRIVER_VERSION" = "575.51.02" ]; then
        check_status 0 "Driver version: $DRIVER_VERSION (Correct!)"
    else
        check_status 1 "Driver version: $DRIVER_VERSION (Expected 575.51.02)"
    fi
    
    # Get GPU info
    GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null)
    GPU_MEMORY=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader 2>/dev/null)
    echo -e "   GPU: $GPU_NAME"
    echo -e "   Memory: $GPU_MEMORY"
else
    check_status 1 "nvidia-smi not found"
fi

echo ""
echo "2. PCIE STATUS CHECK"
echo "--------------------"

# Check PCIe generation
PCIE_INFO=$(nvidia-smi -a 2>/dev/null | grep -A 2 "PCIe Generation")
if [ ! -z "$PCIE_INFO" ]; then
    PCIE_MAX=$(echo "$PCIE_INFO" | grep "Max" | awk '{print $3}')
    PCIE_CURRENT=$(echo "$PCIE_INFO" | grep "Current" | awk '{print $3}')
    
    if [ "$PCIE_CURRENT" = "$PCIE_MAX" ] || [ "$PCIE_CURRENT" -ge 4 ]; then
        check_status 0 "PCIe Generation: $PCIE_CURRENT/$PCIE_MAX"
    else
        check_status 1 "PCIe Generation: $PCIE_CURRENT/$PCIE_MAX (BOTTLENECK!)"
        echo -e "${YELLOW}   WARNING: PCIe bandwidth is severely limited!${NC}"
        echo "   This is causing significant performance loss."
    fi
fi

# Check PCIe link width
PCIE_WIDTH=$(nvidia-smi -a 2>/dev/null | grep -A 2 "Link Width" | tail -1)
if [ ! -z "$PCIE_WIDTH" ]; then
    echo "   PCIe Width: $PCIE_WIDTH"
fi

echo ""
echo "3. POWER STATUS"
echo "---------------"

# Check power limit
POWER_LIMIT=$(nvidia-smi -q -d POWER 2>/dev/null | grep "Power Limit" | head -1 | awk '{print $4, $5}')
POWER_DRAW=$(nvidia-smi -q -d POWER 2>/dev/null | grep "Power Draw" | head -1 | awk '{print $4, $5}')

if [ ! -z "$POWER_LIMIT" ]; then
    echo "   Power Limit: $POWER_LIMIT"
    echo "   Current Draw: $POWER_DRAW"
    
    # Check if power limit is reasonable (should be around 180W for RTX 5060 Ti)
    LIMIT_NUM=$(echo $POWER_LIMIT | awk '{print $1}' | cut -d'.' -f1)
    if [ "$LIMIT_NUM" -ge 170 ]; then
        check_status 0 "Power limit is correct"
    else
        check_status 1 "Power limit may be too low"
    fi
fi

echo ""
echo "4. SYSTEM INFORMATION"
echo "---------------------"
echo "   Kernel: $(uname -r)"
echo "   OS: $(lsb_release -d | cut -f2)"

# Check for nouveau
if lsmod | grep -q nouveau; then
    check_status 1 "Nouveau driver is loaded (conflict!)"
else
    check_status 0 "Nouveau driver not loaded"
fi

echo ""
echo "5. PERFORMANCE TESTING"
echo "----------------------"
echo ""
echo "To run Unigine Superposition benchmark:"
echo "1. Navigate to your Unigine Superposition directory"
echo "2. Run: ./Superposition -preset 2"
echo "   (Preset 2 = 1080P Extreme)"
echo ""
echo "Expected scores with proper configuration:"
echo "- RTX 5060 Ti: 10,500-11,500 points"
echo "- Current issue score: ~8,400 points"
echo ""

# Save results
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="verification_${TIMESTAMP}.log"

echo "Saving detailed log to: $LOG_FILE"
{
    echo "Verification Report - $TIMESTAMP"
    echo "================================="
    echo ""
    nvidia-smi
    echo ""
    echo "Detailed GPU Information:"
    nvidia-smi -a
} > "$LOG_FILE" 2>&1

echo ""
echo "==========================================="
echo "Verification complete!"
echo "==========================================="

# Summary
echo ""
if [ "$PCIE_CURRENT" -lt 4 ] 2>/dev/null; then
    echo -e "${RED}CRITICAL ISSUE:${NC} PCIe Gen $PCIE_CURRENT bottleneck detected!"
    echo "This must be fixed in BIOS for proper performance."
fi

if [ "$DRIVER_VERSION" != "575.51.02" ]; then
    echo -e "${YELLOW}Note:${NC} Driver version is not 575.51.02"
fi