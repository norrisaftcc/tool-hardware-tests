# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a hardware testing tools repository for debugging and optimizing system performance. As of August 2025, we're working with the latest NVIDIA RTX 50-series GPUs (Blackwell architecture) including the RTX 5060 Ti and RTX 5070 series.

## Wallis PC - Hardware Configuration

**System:** Code name "Wallis" - Linux Mint system for AI/GPU compute workloads

**GPU:** NVIDIA GeForce RTX 5060 Ti (MSI variant)
- Architecture: Blackwell (5nm process, GB206 chip)
- VRAM: 8GB or 16GB GDDR7 @ 28 Gbps
- Power Limit: 180W TDP (correctly configured)
- Driver Version: 575.64.03 (575.51.02 being tested as alternative)
- Launch Date: January 2025

**Current Performance Issue:**
- Benchmark Score: ~8400 (significantly below expected 12000-14000 range)
- Performance Gap: ~30-40% underperformance vs other RTX 5060 Ti systems

**Root Causes Identified:**

1. **PCIe Bandwidth Bottleneck (PRIMARY ISSUE):**
   - Current State: PCIe Gen 2.0 x8 (4 GB/s bandwidth)
   - Expected State: PCIe Gen 5.0 x16 (126 GB/s bandwidth)
   - Impact: 32x bandwidth reduction causing severe performance throttling
   - Solution: BIOS configuration changes required
   
2. **Driver Power Management Issue (SECONDARY):**
   - Problem: GPU stuck in P5 (idle) state with software power capping active
   - Solution Applied: `nvidia-settings -a "[gpu:0]/GPUPowerMizerMode=1"`
   - Result: Now reaches P0 (max performance) state, but PCIe bottleneck remains

**Known RTX 50-Series Considerations:**
- Early Linux driver support may have performance issues
- PCIe Gen 5 support required for optimal performance
- GDDR7 memory requires proper cooling and power delivery

## Development Setup

As this is a new repository with minimal structure, follow these guidelines when developing:

1. **Project Structure**: When adding new code, organize files logically based on their purpose (e.g., `src/` for source code, `tests/` for test files, `docs/` for documentation if needed).

2. **Language Choice**: Determine the appropriate programming language based on the hardware testing requirements (Python for scripts, C/C++ for low-level hardware interaction, etc.).

## Common Commands

Since the project is in initial stages, standard commands will depend on the technology stack chosen:

- For Python projects: Consider using `pytest` for testing, `black` for formatting, `flake8` or `ruff` for linting
- For C/C++ projects: Consider using `make` for building, `valgrind` for memory testing
- For shell scripts: Use `shellcheck` for linting

## Architecture Notes

When implementing hardware testing tools, consider:

- Modular design to support different hardware components
- Clear separation between test execution logic and hardware interface layers
- Comprehensive error handling for hardware failures
- Logging capabilities for debugging hardware issues

## Hardware Testing Considerations

When developing hardware testing tools:
- Ensure proper error handling for hardware timeouts and failures
- Consider implementing retry mechanisms for flaky hardware interactions
- Document hardware dependencies and requirements clearly
- Include safety checks to prevent hardware damage during testing
- always use gh as you have auth status, use issues and pull requests for good teamwork

## Custom Agents Available

This repository has specialized agents configured for specific tasks:

### linux-hardware-debugger
Use this agent for:
- Diagnosing GPU detection issues (e.g., Ollama not using GPU)
- Troubleshooting hardware performance problems on Linux Mint
- Debugging CUDA/ROCm issues
- Running and analyzing system benchmarks
- Investigating kernel panics or system freezes during AI workloads
- Resolving driver conflicts and hardware compatibility issues

Example usage: When encountering hardware-related performance issues or system instability, invoke the linux-hardware-debugger agent for specialized diagnostic expertise.