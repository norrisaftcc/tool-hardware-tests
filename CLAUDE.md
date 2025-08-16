# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a hardware testing tools repository currently in initial development phase. The repository appears to be intended for hardware-related testing utilities and tools.

## Wallis PC - Hardware Configuration

**GPU:** NVIDIA GeForce RTX 5060 Ti (MSI)
- Power Limit: 180W (correctly configured)
- Current benchmark score: ~8400 (expected: ~12000-14000)
- Driver: 575.64.03 (testing 575.51.02 as alternative)

**Issues Found:**
1. **PCIe Bottleneck (CRITICAL):** GPU running at PCIe Gen 2 x8 instead of Gen 5 x16
   - Current: Gen 2 x8 = 4 GB/s bandwidth
   - Expected: Gen 5 x16 = 126 GB/s bandwidth
   - This explains the ~30% performance loss
   
2. **Software Power Capping:** Was stuck in P5 state with SW Power Cap active
   - Fixed with: `nvidia-settings -a "[gpu:0]/GPUPowerMizerMode=1"`
   - Now correctly reaches P0 state but benchmark still low due to PCIe issue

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

The repository is currently empty except for README.md. When implementing hardware testing tools, consider:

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