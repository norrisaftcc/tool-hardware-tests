# Hardware Testing Tools Repository

A collection of diagnostic scripts and benchmarking tools for Linux Mint system "Wallis" - tracking hardware issues, performance benchmarks, and solutions.

## System Specifications (Wallis)

- **OS**: Linux Mint (Ubuntu-based)
- **GPU**: NVIDIA GeForce RTX 4090
- **Driver Issues**: Intermittent GPU detection problems
- **Current Focus**: Resolving GPU driver issues and benchmarking with Superposition

## Repository Structure

```
tool-hardware-tests/
├── diagnostics/           # System diagnostic scripts
│   ├── gpu-check.sh      # GPU detection and driver diagnostics
│   └── system-info.sh    # Complete system information gathering
├── benchmarks/           # Performance testing
│   ├── results/         # Benchmark results over time
│   └── configs/         # Benchmark configurations
├── issues/              # Documented problems
│   └── solutions/       # Verified fixes and workarounds
└── CLAUDE.md           # Instructions for Claude Code AI assistant
```

## Quick Start

### Run System Diagnostics
```bash
# Complete system information
./diagnostics/system-info.sh

# GPU-specific diagnostics
./diagnostics/gpu-check.sh
```

### Common Procedures

#### GPU Driver Recovery
1. Run GPU diagnostics: `./diagnostics/gpu-check.sh`
2. Check for driver conflicts in the output
3. If driver issues detected, consider:
   - Reinstalling NVIDIA drivers
   - Checking for kernel module conflicts
   - Verifying BIOS/UEFI settings for GPU

#### Benchmark Testing
1. Ensure GPU is properly detected first
2. Run Superposition or other benchmarks
3. Save results to `benchmarks/results/` with timestamp

## Known Issues

- **GPU Detection**: NVIDIA RTX 4090 intermittently not detected
- **Ollama**: Performance issues when GPU not properly initialized
- **Superposition**: Requires working GPU drivers to run

## Contributing

When adding new diagnostic tools or documenting solutions:
1. Place scripts in appropriate directories
2. Make scripts executable: `chmod +x script.sh`
3. Document findings in issues/solutions
4. Commit with descriptive messages

## Related Tools

- **Ollama**: Local LLM deployment (requires GPU for optimal performance)
- **Superposition**: GPU benchmark tool
- **nvidia-smi**: NVIDIA System Management Interface