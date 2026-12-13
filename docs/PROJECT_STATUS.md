# Project Status

**Last Updated:** February 25, 2026  
**Version:** 0.2.0  
**Status:** Production-Ready

---

## Overview

This project provides a comprehensive suite of tools for managing libvirt VMs in automated environments. It consists of two complementary tools that work together to provide end-to-end VM lifecycle management.

## Tools

### 1. Ansible Deployer (v0.1.0+)

**Purpose:** Deploy Ansible playbooks to ephemeral VMs with automatic cleanup.

**Maturity:** Stable, production-ready  
**Test Coverage:** 209 tests, 100% pass rate  
**Documentation:** Complete

**Key Features:**
- **Multi-host libvirt connections** — search for VMs across multiple libvirt hosts
- Tag-based VM selection with exclusion filters
- Multi-VM allocation for distributed testing
- Automatic VM reset (wipefs + reboot)
- Comprehensive logging (stdout + JSON)
- Metadata-based locking
- Network-based VM selection
- Per-host network configuration for IP resolution

**Use Cases:**
- CI/CD pipelines
- Infrastructure testing
- Distributed system testing
- Ephemeral test environments

### 2. VM Manager (v0.2.0 - New!)

**Purpose:** Monitor VMs and automatically manage tags based on SSH connectivity.

**Maturity:** Newly released, production-ready  
**Test Coverage:** 210 tests, 100% pass rate  
**Documentation:** Complete (2,400+ lines)

**Key Features:**
- Event-driven VM monitoring (libvirt lifecycle events)
- SSH connectivity verification with retry logic
- Automatic tag management
- Boot management (start shutdown VMs)
- Debouncing during reboots
- Parallel processing with asyncio
- Full NixOS integration

**Use Cases:**
- Automated VM provisioning workflows
- CI/CD VM pool management
- Development environment management
- Self-service VM allocation

## Current Status (v0.2.0)

### What's Complete ✅

#### Implementation
- ✅ VM Manager core functionality (~2,400 lines)
- ✅ Event-driven architecture with asyncio
- ✅ SSH verification with full authentication
- ✅ Intelligent retry logic (SSH + IP resolution)
- ✅ Debouncing for VM reboots
- ✅ Boot management modes
- ✅ Graceful shutdown handling
- ✅ Shared library (`vm_tools_common`)

#### Testing
- ✅ 210 VM Manager unit tests
- ✅ 8 manual tests with real VMs
- ✅ 100% test pass rate (424/424 total)
- ✅ Mocked dependencies for isolation

#### Documentation
- ✅ User guide (~575 lines)
- ✅ Architecture guide (~865 lines)
- ✅ Testing guide (~750 lines)
- ✅ NixOS module docs (~435 lines)
- ✅ Updated main README
- ✅ Complete CHANGELOG

#### Nix Integration
- ✅ NixOS module with all options
- ✅ Systemd service with security hardening
- ✅ Separate packages (ansible-deployer, vm-manager)
- ✅ Overlay for distribution
- ✅ 4 real-world configuration examples

### Code Metrics

| Component | Lines of Code | Tests | Documentation |
|-----------|---------------|-------|---------------|
| Ansible Deployer | ~2,400 | 214 | ~3,000 |
| VM Manager | ~2,400 | 210 | ~2,625 |
| Shared Library | ~450 | Covered by both | - |
| **Total** | **~5,250** | **424** | **5,625+** |

### Test Coverage

```
Total Tests: 424/424 (100% pass rate)
├── Shared/Deployer: 214 tests
│   ├── test_allocate_vms.py: 43 tests (allocation, multi-host allocation, auto-exclude broken)
│   ├── test_integration.py: 45 tests (config, VMManager multi-host, executor, metadata, workflow)
│   ├── test_vm_operations.py: 50 tests (tag CRUD, IP resolution, state strings, setMetadata API, XML fallback)
│   ├── test_metadata_manager.py: 41 tests (get/set/claim/clear metadata)
│   ├── test_log_prefix.py: 20 tests (prefix sanitization, subdirectory creation, repeat suffixes)
│   ├── test_tag_filters.py: 14 tests (required/exclude tag matching)
│   └── test_vm_manager.py: 1 test (connect() handle leak regression)
└── VM Manager: 210 tests
    ├── test_tag_cleaner.py: 91 tests (two-phase timeout, _wait_for_vm_ssh, race conditions, broken tag, in_use check, on-broken script, repair flow, CancelledError handling)
    ├── test_daemon.py: 74 tests (event filtering, stale tags, startup scan, stale scan loop, auto-exclude, broken_timeout/on_broken_delay init)
    ├── test_ssh_checker.py: 23 tests
    ├── test_event_monitor.py: 15 tests
    └── test_vm_tracker.py: 7 tests
```

### Documentation Coverage

```
Total Documentation: 5,625+ lines
├── Ansible Deployer: ~3,000 lines
│   ├── Quick Start Guide
│   ├── Usage Guide
│   ├── VM Tagging Guide
│   ├── Network Interface Selection
│   ├── Wrapper Script Examples
│   └── Technical Notes
├── VM Manager: ~2,625 lines
│   ├── README.md: ~575 lines
│   ├── ARCHITECTURE.md: ~865 lines
│   ├── TESTING.md: ~750 lines
│   └── NixOS Module README: ~435 lines
└── Main README: Updated with both tools
```

## Project Structure

```
ansible-vm-deployer/
├── packages/                  # One pyproject.toml per Python package
│   ├── ansible-deployer/      # Ansible deployment tool
│   │   └── src/ansible_deployer/
│   │       ├── cli.py             # Command-line interface
│   │       ├── vm_manager.py      # libvirt VM management
│   │       ├── ansible_executor.py # Ansible playbook execution
│   │       ├── vm_reset.py        # VM reset functionality
│   │       └── config.py          # Configuration management
│   ├── vm-manager/            # VM monitoring daemon
│   │   └── src/vm_manager/
│   │       ├── cli.py             # Command-line interface
│   │       ├── daemon.py          # Main daemon with signal handling
│   │       ├── event_monitor.py   # Libvirt event monitoring
│   │       ├── ssh_checker.py     # SSH connectivity verification
│   │       ├── tag_cleaner.py     # Tag cleanup orchestration
│   │       └── vm_tracker.py      # Session management
│   └── vm-tools-common/       # Shared library (used by both tools)
│       └── src/vm_tools_common/
│           ├── vm_operations.py   # Common VM operations
│           ├── metadata_manager.py # VM metadata management
│           ├── libvirt_connection.py # Connection management
│           ├── tag_filters.py     # Tag filtering logic
│           └── exceptions.py      # Common exceptions
├── docs/
│   ├── QUICKSTART.md          # Quick start guide
│   ├── USAGE.md               # Ansible deployer usage
│   ├── VM_TAGGING.md          # VM tagging guide
│   ├── NETWORK_INTERFACE_SELECTION.md
│   ├── WRAPPER_EXAMPLES.md    # Wrapper examples
│   ├── TECHNICAL_NOTES.md     # Technical details
│   ├── PROJECT_STATUS.md      # This file
│   └── vm-manager/            # VM Manager docs (NEW)
│       ├── README.md          # User guide
│       ├── ARCHITECTURE.md    # Architecture
│       └── TESTING.md         # Testing guide
├── nixos-modules/             # NixOS integration (NEW)
│   ├── vm-manager.nix         # NixOS module
│   ├── example-configuration.nix # Examples
│   └── README.md              # Module docs
├── tests/
│   ├── ansible_deployer/      # Deployer tests
│   ├── vm_manager/            # VM Manager tests
│   └── vm_tools_common/       # Shared library tests
├── playbooks/                 # Example playbooks
├── flake.nix                  # Nix packages + overlay
├── pyproject.toml             # Shared black/ruff/mypy configuration
├── CHANGELOG.md               # Version history
└── README.md                  # Main documentation
```

## Architecture Highlights

### Shared Library Design

Both tools now share common functionality through `vm_tools_common`:

```
┌─────────────────────┐     ┌─────────────────────┐
│ Ansible Deployer    │     │ VM Manager          │
│                     │     │                     │
│ - Deploy playbooks  │     │ - Monitor events    │
│ - Allocate VMs      │     │ - Verify SSH        │
│ - Reset VMs         │     │ - Manage tags       │
└──────────┬──────────┘     └──────────┬──────────┘
           │                           │
           └───────────┬───────────────┘
                       │
           ┌───────────▼────────────┐
           │   vm_tools_common      │
           │                        │
           │ - VM operations        │
           │ - Tag filtering        │
           │ - Libvirt connection   │
           │ - Common exceptions    │
           └────────────────────────┘
```

### VM Manager Architecture

Event-driven, async-first design:

```
┌──────────────────────────────────────────────────┐
│                   Daemon                         │
│  - Signal handling (SIGTERM/SIGINT)             │
│  - Asyncio event loop management                │
│  - Component orchestration                      │
└────────┬─────────────────────────────────────────┘
         │
    ┌────┴────┬──────────┬──────────────────┐
    │         │          │                  │
┌───▼────┐ ┌─▼─────┐ ┌──▼───────┐ ┌────────▼──────┐
│ Event  │ │ SSH   │ │   Tag    │ │  VM Tracker   │
│Monitor │ │Checker│ │ Cleaner  │ │               │
│        │ │       │ │          │ │ - Sessions    │
│ Libvirt│ │ Retry │ │ Cleanup  │ │ - Debouncing  │
│ Events │ │ Logic │ │ Logic    │ │ - Concurrency │
└────────┘ └───────┘ └──────────┘ └───────────────┘
```

## Key Technical Decisions

1. **Async/await:** Used asyncio for I/O-bound concurrency (better than threading)
2. **Event-driven:** React to libvirt events, not polling (efficient resource usage)
3. **Shared library:** Eliminates code duplication between tools
4. **IP retry logic:** Handle DHCP lease renewal during rapid VM restarts
5. **Debouncing:** Prevent duplicate processing during reboots
6. **Full SSH auth:** Complete authentication verification, not just TCP connect

## Performance

### VM Manager

- **Scalability:** Tested with 30+ concurrent VMs
- **Memory:** ~50MB baseline (systemd limit: 512MB)
- **CPU:** Minimal (event-driven, no polling)
- **Response time:**
  - Event detection: <1 second
  - SSH verification: 2-15 seconds (with retry)
  - Tag cleanup: <1 second

## Security

### VM Manager NixOS Module

- DynamicUser with proper permissions (libvirt group)
- NoNewPrivileges, PrivateTmp, ProtectSystem=strict
- Resource limits (512MB memory, 256 tasks)
- Secrets management via agenix/sops-nix
- SSH key file with restricted permissions

## Usage Examples

### Ansible Deployer

```bash
# Deploy to tagged VMs
ansible-deployer deploy \
  --tag test \
  --playbook ./playbooks/setup.yml

# Multi-VM deployment
ansible-deployer deploy \
  --tag production \
  --vm-count 3 \
  --playbook ./cluster-setup.yml
```

### VM Manager

```bash
# Direct CLI usage
sudo nix develop -c python3 -m vm_manager.cli \
  --tag provision-me \
  --ssh-username root \
  --ssh-key ~/.ssh/id_ed25519

# NixOS service
services.vm-manager = {
  enable = true;
  tags = [ "provision-me" ];
  ssh = {
    username = "root";
    keyFile = /root/.ssh/vm-manager-key;
  };
};
```

## Workflow Integration

These tools work together to provide complete VM lifecycle management:

```
┌───────────────────────────────────────────────────────┐
│                VM Lifecycle Workflow                  │
└───────────────────────────────────────────────────────┘

1. Create VM and tag with "provision-me"
   └─→ virsh desc vm-name --config "provision-me"

2. VM Manager detects VM start event
   └─→ Monitors for SSH connectivity
       └─→ Verifies full SSH authentication
           └─→ Removes "provision-me" tag
               └─→ Adds "used" tag

3. VM is now available for use
   └─→ Ansible Deployer finds VM with "used" tag
       └─→ Deploys playbook
           └─→ Resets VM (wipefs + reboot)
               └─→ Marks as available

4. Cycle repeats
   └─→ VM Manager can optionally boot shutdown VMs
```

## Release History

### v0.2.0 (February 11, 2026) - Current

**Major Release: VM Manager**

- Added complete VM Manager tool (~2,400 lines)
- Created shared library (`vm_tools_common`)
- Added 174 unit tests (100% pass rate)
- Created comprehensive documentation (~2,625 lines)
- Added NixOS module with examples
- Updated project structure and README

### v0.1.0 (February 9, 2026)

**Initial Release: Ansible Deployer**

- Tag-based VM selection
- Multi-VM allocation
- Automatic VM reset
- Comprehensive logging
- Nix flake support

## Future Enhancements (Potential)

### Short Term
- [ ] Add Prometheus metrics export
- [ ] Add webhook notifications
- [ ] GitHub Actions CI/CD workflow
- [ ] Tag v0.2.0 release

### Long Term
- [ ] Publish to nixpkgs
- [ ] Container images
- [ ] VM provisioning templates
- [ ] Web dashboard

## Maintenance

### Running Tests

```bash
# All tests
sudo nix develop -c python3 -m pytest tests/ -v

# Specific component
sudo nix develop -c python3 -m pytest tests/vm_manager/ -v
```

### Building Packages

```bash
# Validate flake
nix flake check

# Build vm-manager
nix build .#vm-manager

# Build ansible-deployer
nix build .#ansible-deployer
```

## Support

### Documentation

- **Main README:** [README.md](../README.md)
- **Ansible Deployer:** [docs/](../docs/)
- **VM Manager:** [docs/vm-manager/](vm-manager/)
- **NixOS Module:** [nixos-modules/README.md](../nixos-modules/README.md)

### Issues

Report issues with detailed information:
- Tool version
- Operating system
- Libvirt version
- Steps to reproduce
- Expected vs actual behavior

## License

MIT License - See [LICENSE](../LICENSE) file

## Author

Dennis Vestergaard Værum (github@varum.dk)

---

**Project Quality Metrics:**

- ✅ 100% test pass rate (424/424 tests)
- ✅ Comprehensive documentation (5,625+ lines)
- ✅ Production-ready code quality
- ✅ Professional project structure
- ✅ Security hardening (NixOS module)
- ✅ Full NixOS integration
- ✅ Clean git history

**Status: Ready for Production Use** 🚀
