#!/bin/bash

# GPU Diagnostic Script for Linux Systems
# Helps diagnose GPU driver and rendering issues

echo "=== GPU Hardware Diagnostic Tool ==="
echo "Date: $(date)"
echo ""

echo "=== System Information ==="
lsb_release -a 2>/dev/null || cat /etc/os-release
uname -r
echo ""

echo "=== GPU Hardware Detection ==="
echo "PCI Devices:"
lspci | grep -E 'VGA|3D|Display' || echo "No GPU devices found in lspci"
echo ""

echo "=== Kernel Modules ==="
echo "NVIDIA modules:"
lsmod | grep nvidia || echo "No NVIDIA modules loaded"
echo ""
echo "Nouveau modules:"
lsmod | grep nouveau || echo "No nouveau modules loaded"
echo ""
echo "AMD modules:"
lsmod | grep -E 'amdgpu|radeon' || echo "No AMD modules loaded"
echo ""

echo "=== Driver Status ==="
echo "NVIDIA Driver:"
if command -v nvidia-smi &> /dev/null; then
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv
else
    echo "nvidia-smi not found - NVIDIA driver not installed or not working"
fi
echo ""

echo "Available drivers:"
if command -v ubuntu-drivers &> /dev/null; then
    ubuntu-drivers list 2>/dev/null || echo "Unable to list drivers"
else
    echo "ubuntu-drivers tool not found"
fi
echo ""

echo "=== OpenGL/Rendering Information ==="
if command -v glxinfo &> /dev/null; then
    echo "Direct Rendering:"
    glxinfo | grep "direct rendering"
    echo ""
    echo "OpenGL Renderer:"
    glxinfo | grep "OpenGL renderer"
    echo ""
    echo "OpenGL Version:"
    glxinfo | grep "OpenGL version"
else
    echo "glxinfo not found - install mesa-utils package"
fi
echo ""

echo "=== Vulkan Information ==="
if command -v vulkaninfo &> /dev/null; then
    vulkaninfo --summary 2>/dev/null | head -20 || echo "Vulkan not available"
else
    echo "vulkaninfo not found - install vulkan-tools package"
fi
echo ""

echo "=== Prime/Hybrid Graphics ==="
if command -v prime-select &> /dev/null; then
    echo "Current prime selection:"
    prime-select query 2>/dev/null
else
    echo "prime-select not found - not a hybrid graphics system or nvidia-prime not installed"
fi
echo ""

echo "=== Display Server ==="
echo "Display server type:"
echo $XDG_SESSION_TYPE
if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
    echo "Warning: Running Wayland. Some GPU features may behave differently."
fi
echo ""

echo "=== Recent GPU-related kernel messages ==="
dmesg | grep -E -i 'nvidia|nouveau|amdgpu|radeon|gpu|vga' | tail -20
echo ""

echo "=== Recommendations ==="
if lsmod | grep -q nouveau; then
    echo "⚠️  Nouveau driver detected. For better performance with NVIDIA GPUs, install proprietary drivers:"
    echo "   sudo ubuntu-drivers autoinstall"
fi

if glxinfo 2>/dev/null | grep -q "llvmpipe"; then
    echo "⚠️  Software rendering (llvmpipe) detected! GPU acceleration is not working."
    echo "   This will cause extremely poor 3D performance."
    echo "   Install appropriate GPU drivers for your hardware."
fi

if ! command -v nvidia-smi &> /dev/null && lspci | grep -q NVIDIA; then
    echo "⚠️  NVIDIA GPU detected but nvidia-smi not found."
    echo "   Install NVIDIA drivers: sudo ubuntu-drivers autoinstall"
fi

echo ""
echo "=== Diagnostic Complete ==="
echo "Save this output when reporting GPU issues."