#!/bin/bash

echo "=== System Information Diagnostic ==="
echo "Date: $(date)"
echo ""

echo "=== OS Information ==="
lsb_release -a 2>/dev/null || cat /etc/os-release
echo ""

echo "=== Kernel ==="
uname -a
echo ""

echo "=== CPU Information ==="
lscpu | grep -E "Model name|CPU\(s\)|Thread|Core|Socket|MHz"
echo ""

echo "=== Memory ==="
free -h
echo ""

echo "=== GPU Information ==="
if command -v nvidia-smi &> /dev/null; then
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv
else
    echo "NVIDIA driver not detected"
fi

if command -v rocm-smi &> /dev/null; then
    rocm-smi --showproductname
else
    echo "AMD ROCm not detected"
fi

lspci | grep -E "VGA|3D|Display"
echo ""

echo "=== Storage ==="
df -h | grep -E "^/dev/"
echo ""

echo "=== Network Interfaces ==="
ip -brief addr show
echo ""

echo "=== Loaded Kernel Modules (GPU-related) ==="
lsmod | grep -E "nvidia|amdgpu|radeon|nouveau|i915" | head -10
echo ""

echo "=== OpenGL Information ==="
if command -v glxinfo &> /dev/null; then
    glxinfo | grep -E "OpenGL renderer|OpenGL version"
else
    echo "glxinfo not available"
fi
echo ""

echo "=== Vulkan Information ==="
if command -v vulkaninfo &> /dev/null; then
    vulkaninfo --summary 2>/dev/null | head -20
else
    echo "vulkaninfo not available"
fi