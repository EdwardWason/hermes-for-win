# hermes-for-win | Windows 系统一键安装部署 hermes Agent 和 WebUI

[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://learn.microsoft.com/powershell/)
[![WSL](https://img.shields.io/badge/WSL2-Ubuntu-orange.svg)](https://learn.microsoft.com/windows/wsl/)

## 🤖 Windows 用户的 hermes 福音

hermes 是一个强大的 AI Agent，但在 Windows 上安装配置非常复杂，需要手动设置 WSL、配置环境、管理后台运行等。

**hermes-for-win** 就是为了解决这个问题：它提供一键安装、自动配置、后台运行、开机自启、自动更新等完整功能，让 Windows 用户也能轻松使用 hermes！

- 🚀 **一键安装** - 自动下载、配置并启动 hermes Agent 和 WebUI
- 🔧 **开机自启** - Windows 登录时自动启动服务
- 💻 **后台运行** - 无窗口静默运行，不打扰日常使用
- 🔄 **自动更新** - 一键检查并更新到最新版本
- 📊 **状态监控** - 随时查看服务运行状态和日志

---

## ✨ 功能特性 | Features

### 管理脚本 | Management Scripts

| 脚本 | 功能 | 说明 |
|------|------|------|
| `install-hermes.ps1` | 一键安装 | 自动下载、配置并启动所有服务 |
| `check-status.ps1` | 查看状态 | 检查 WSL、进程和定时任务状态 |
| `start-services.ps1` | 启动服务 | 启动 hermes Agent 和 WebUI |
| `stop-services.ps1` | 停止服务 | 停止所有 hermes 相关进程 |
| `update-hermes.ps1` | 自动更新 | 检查并应用 GitHub 最新版本 |
| `setup-autostart.ps1` | 配置自启 | 配置 Windows 定时任务开机自启 |

### 系统要求 | System Requirements

| 组件 | 要求 |
|------|------|
| **操作系统** | Windows 10 (2004+) / Windows 11 |
| **WSL** | WSL2 已启用并安装 Ubuntu |
| **内存** | 至少 4GB 可用内存 |
| **磁盘** | 至少 5GB 可用空间 |

---

## 🚀 快速开始 | Quick Start

### 一键安装（推荐）| One-Click Install (Recommended)

```powershell
# 1. 下载并解压最新发布包
# Download and extract the latest release

# 2. 进入脚本目录
cd scripts

# 3. 运行安装脚本
.\install-hermes.ps1

# 4. 访问 WebUI
# 浏览器打开: http://localhost:8788
```

### 日常管理 | Daily Management

```powershell
# 查看服务状态
.\check-status.ps1

# 启动服务
.\start-services.ps1

# 停止服务
.\stop-services.ps1

# 更新到最新版本
.\update-hermes.ps1
```

---

## 📦 安装说明 | Installation

### 前置要求 | Prerequisites

#### 1. 启用 WSL2 | Enable WSL2

如果还没有安装 WSL，以管理员身份打开 PowerShell：

```powershell
wsl --install
```

重启电脑后，设置 Ubuntu 用户名和密码。

#### 2. 验证 WSL | Verify WSL

```powershell
wsl -l -v
```

应该看到类似输出：
```
  NAME      STATE           VERSION
* Ubuntu    Running         2
```

---

### 方法一：通过 Releases 安装（推荐）| Method 1: Install via Releases (Recommended)

1. **下载发布包 | Download Release Package**：
   - 访问 [GitHub Releases](https://github.com/your-username/hermes-for-win/releases)
   - 下载最新版本的 `hermes-for-win.zip` 文件

2. **解压并运行 | Extract and Run**：
   - 解压 `hermes-for-win.zip` 到任意目录
   - 打开 PowerShell，进入 `scripts` 目录
   - 运行：`.\install-hermes.ps1`

3. **访问 WebUI | Access WebUI**：
   - 打开浏览器访问：http://localhost:8788

---

### 方法二：从 GitHub 仓库安装 | Method 2: Install from GitHub Repository

1. **克隆仓库 | Clone Repository**：
   ```bash
   git clone https://github.com/your-username/hermes-for-win.git
   cd hermes-for-win
   ```

2. **运行安装脚本 | Run Install Script**：
   ```powershell
   cd scripts
   .\install-hermes.ps1
   ```

---

## 📁 项目结构 | Project Structure

```
hermes-for-win/
├── LICENSE                     # MIT 许可证 / MIT License
├── README.md                   # 本文件 / This file
├── scripts/
│   ├── install-hermes.ps1      # 一键安装脚本 / One-click installer
│   ├── check-status.ps1        # 状态检查 / Status check
│   ├── start-services.ps1      # 启动服务 / Start services
│   ├── stop-services.ps1       # 停止服务 / Stop services
│   ├── update-hermes.ps1       # 自动更新 / Auto-update
│   └── setup-autostart.ps1     # 配置自启 / Setup auto-start
└── references/
    └── README.md               # 详细参考文档 / Detailed reference
```

安装后会在以下位置创建文件：

```
%USERPROFILE%\.hermes-for-win\
├── hermes-agent-<version>\     # hermes Agent 安装
├── hermes-webui-<version>\     # hermes WebUI 安装
└── backup-<timestamp>\          # 更新时的备份 / Backups during updates

WSL (Ubuntu):
/root/
├── hermes_autostart.sh          # 启动脚本 / Startup script
└── hermes_logs/                 # 日志文件 / Log files
    ├── autostart.log
    ├── hermes_agent.log
    └── hermes_webui.log
```

---

## 🔒 安全说明 | Security

⚠️ **安全注意事项 | Security Notes**：

- 所有配置和 API 密钥存储在 WSL 的 `/root/.hermes/` 目录中
- Windows 定时任务以当前用户最高权限运行
- 请确保 Windows 用户账户安全
- 不要将包含敏感信息的文件提交到 Git

---

## 🔧 故障排查 | Troubleshooting

### 问题：服务无法启动 | Problem: Services won't start

**检查 WSL**：
```powershell
wsl -l -v
```

**查看日志 | Check logs**：
```powershell
wsl -u root -e bash -c 'tail -50 /root/hermes_logs/hermes_agent.log'
wsl -u root -e bash -c 'tail -50 /root/hermes_logs/hermes_webui.log'
```

### 问题：端口 8788 被占用 | Problem: Port 8788 is in use

```powershell
# 查找占用端口的进程
netstat -ano | findstr :8788

# 结束进程
taskkill /PID <process-id> /F
```

### 问题：开机自启不工作 | Problem: Auto-start not working

1. 按 `Win+R`，输入 `taskschd.msc`
2. 查找 `HermesForWinAutoStart` 任务
3. 查看「历史记录」标签页的错误信息
4. 重新运行：`.\setup-autostart.ps1`

### 完全卸载 | Complete Uninstall

```powershell
# 1. 停止服务
cd scripts
.\stop-services.ps1

# 2. 删除定时任务
Unregister-ScheduledTask -TaskName HermesForWinAutoStart -Confirm:$false

# 3. 删除安装目录
Remove-Item -Recurse -Force $env:USERPROFILE\.hermes-for-win

# 4. 可选：卸载 WSL Ubuntu（如果不再需要）
# wsl --unregister Ubuntu
```

---

## 🙏 致谢 | Acknowledgments

- [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) - 核心 AI Agent / Core AI Agent
- [nesquena/hermes-webui](https://github.com/nesquena/hermes-webui) - Web 界面 / Web Interface

---

## 📄 许可证 | License

MIT License - 详见 [LICENSE](LICENSE)

---

## 🌐 英文版本 | English Version

Looking for English documentation? This README is already bilingual! All sections have both Chinese and English explanations.

Need pure English? Check the references directory for more documentation.
