# hermes-for-win

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://learn.microsoft.com/powershell/)
[![WSL](https://img.shields.io/badge/WSL2-Ubuntu-orange.svg)](https://learn.microsoft.com/windows/wsl/)

🇨🇳 [中文文档](README_CN.md) | 🇺🇸 English

---

## One-click installation and deployment of hermes Agent and WebUI for Windows

hermes is a powerful AI Agent, but installing and configuring it on Windows is very complicated, requiring manual WSL setup, environment configuration, background process management, etc.

**hermes-for-win** is designed to solve this problem: it provides one-click installation, automatic configuration, background operation, auto-start on boot, auto-update and other complete features, allowing Windows users to easily use hermes!

> ⚠️ **Important Notes**:
> - This is a **third-party installer**, not an official release from the hermes-webui team
> - **WSL2 is required** - this installer uses WSL2 under the hood for the Hermes Agent
> - Report issues to [this repository](https://github.com/EdwardWason/hermes-for-win/issues), not the official hermes-webui repo

- 🚀 **One-click Install** - Automatically download, configure and start hermes Agent and WebUI
- 🔧 **Auto-start on Boot** - Automatically start services when Windows logs in
- 💻 **Background Operation** - Silently runs without a window, not disturbing daily use
- 🔄 **Auto-update** - One-click to check and update to the latest version
- 📊 **Status Monitoring** - Check service running status and logs at any time

---

## Features

### Management Scripts

| Script | Function | Description |
|--------|----------|-------------|
| `install-hermes.ps1` | One-click Install | Automatically download, configure and start all services |
| `check-status.ps1` | Check Status | Check WSL, processes and scheduled task status |
| `start-services.ps1` | Start Services | Start hermes Agent and WebUI |
| `stop-services.ps1` | Stop Services | Stop all hermes related processes |
| `update-hermes.ps1` | Auto-update | Check and apply the latest GitHub version |
| `setup-autostart.ps1` | Setup Auto-start | Configure Windows scheduled task for auto-start on boot |

### System Requirements

| Component | Requirement |
|-----------|-------------|
| **OS** | Windows 10 (2004+) / Windows 11 |
| **WSL** | WSL2 enabled and Ubuntu installed |
| **Memory** | At least 4GB available memory |
| **Disk** | At least 5GB available space |

---

## Quick Start

### One-click Install (Recommended)

```powershell
# 1. Download and extract the latest release package

# 2. Enter the scripts directory
cd scripts

# 3. Run the installation script
.\install-hermes.ps1

# 4. Access WebUI
# Open in browser: http://localhost:8787
```

### Daily Management

```powershell
# Check service status
.\check-status.ps1

# Start services
.\start-services.ps1

# Stop services
.\stop-services.ps1

# Update to the latest version
.\update-hermes.ps1
```

---

## Installation

### Prerequisites

#### 1. Enable WSL2

If WSL is not installed yet, open PowerShell as Administrator:

```powershell
wsl --install
```

After restarting your computer, set up Ubuntu username and password.

#### 2. Verify WSL

```powershell
wsl -l -v
```

You should see output similar to:
```
  NAME      STATE           VERSION
* Ubuntu    Running         2
```

---

### Method 1: Install via Releases (Recommended)

1. **Download Release Package**:
   - Visit [GitHub Releases](https://github.com/EdwardWason/hermes-for-win/releases)
   - Download the latest version of `hermes-for-win.zip`

2. **Extract and Run**:
   - Extract `hermes-for-win.zip` to any directory
   - Open PowerShell, enter the `scripts` directory
   - Run: `.\install-hermes.ps1`

3. **Access WebUI**:
   - Open browser and visit: http://localhost:8787

---

### Method 2: Install from GitHub Repository

1. **Clone Repository**:
   ```bash
   git clone https://github.com/EdwardWason/hermes-for-win.git
   cd hermes-for-win
   ```

2. **Run Install Script**:
   ```powershell
   cd scripts
   .\install-hermes.ps1
   ```

---

## Project Structure

```
hermes-for-win/
├── LICENSE                     # MIT License
├── README.md                   # This file
├── README_CN.md                # 中文文档 / Chinese documentation
├── scripts/
│   ├── install-hermes.ps1      # One-click installer
│   ├── check-status.ps1        # Status check
│   ├── start-services.ps1      # Start services
│   ├── stop-services.ps1       # Stop services
│   ├── update-hermes.ps1       # Auto-update
│   └── setup-autostart.ps1     # Setup auto-start
└── references/
    └── README.md               # Detailed reference
```

After installation, files will be created at:

```
%USERPROFILE%\.hermes-for-win\
├── hermes-agent-<version>\     # hermes Agent installation
├── hermes-webui-<version>\     # hermes WebUI installation
└── backup-<timestamp>\          # Backups during updates

WSL (Ubuntu):
/root/
├── hermes_autostart.sh          # Startup script
└── hermes_logs/                 # Log files
    ├── autostart.log
    ├── hermes_agent.log
    └── hermes_webui.log
```

---

## Security

⚠️ **Security Notes**:

- All configuration and API keys are stored in WSL's `/root/.hermes/` directory
- Windows scheduled task runs with current user's highest privileges
- Please ensure your Windows user account is secure
- Do not commit files containing sensitive information to Git

---

## Troubleshooting

### Problem: Services won't start

**Check WSL**:
```powershell
wsl -l -v
```

**Check logs**:
```powershell
wsl -u root -e bash -c 'tail -50 /root/hermes_logs/hermes_agent.log'
wsl -u root -e bash -c 'tail -50 /root/hermes_logs/hermes_webui.log'
```

### Problem: Port 8787 is in use

```powershell
# Find the process using the port
netstat -ano | findstr :8787

# End the process
taskkill /PID <process-id> /F
```

### Problem: Auto-start not working

1. Press `Win+R`, type `taskschd.msc`
2. Find the `HermesForWinAutoStart` task
3. Check the error information in the "History" tab
4. Re-run: `.\setup-autostart.ps1`

### Complete Uninstall

```powershell
# 1. Stop services
cd scripts
.\stop-services.ps1

# 2. Delete scheduled task
Unregister-ScheduledTask -TaskName HermesForWinAutoStart -Confirm:$false

# 3. Delete installation directory
Remove-Item -Recurse -Force $env:USERPROFILE\.hermes-for-win

# 4. Optional: Uninstall WSL Ubuntu (if no longer needed)
# wsl --unregister Ubuntu
```

---

## Acknowledgments

- [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) - Core AI Agent
- [nesquena/hermes-webui](https://github.com/nesquena/hermes-webui) - Web Interface

---

## License

MIT License - see [LICENSE](LICENSE) for details
