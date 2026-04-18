# hermes-for-win - One-click Install Script
# Installs and configures hermes Agent and hermes-webui on Windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - One-click Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallDir = "$env:USERPROFILE\.hermes-for-win"

Write-Host "[1/8] Checking pre-requisites..." -ForegroundColor Yellow

# Check if WSL is installed
try {
    $wslVersion = wsl --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Error: WSL is not installed!" -ForegroundColor Red
        Write-Host "Please install WSL first by running:" -ForegroundColor Yellow
        Write-Host "  wsl --install" -ForegroundColor Cyan
        exit 1
    }
    Write-Host "  OK: WSL is installed" -ForegroundColor Green
} catch {
    Write-Host "Error: WSL check failed!" -ForegroundColor Red
    exit 1
}

# Check if Ubuntu is installed
try {
    $distros = wsl -l -v 2>&1 | Select-String "Ubuntu"
    if (-not $distros) {
        Write-Host "Error: Ubuntu is not installed in WSL!" -ForegroundColor Red
        Write-Host "Please install Ubuntu first by running:" -ForegroundColor Yellow
        Write-Host "  wsl --install -d Ubuntu" -ForegroundColor Cyan
        exit 1
    }
    Write-Host "  OK: Ubuntu is installed" -ForegroundColor Green
} catch {
    Write-Host "Error: Ubuntu check failed!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[2/8] Creating installation directory..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
Write-Host "  OK: $InstallDir" -ForegroundColor Green

Write-Host ""
Write-Host "[3/8] Downloading latest hermes-agent..." -ForegroundColor Yellow
$agentVersion = "v2026.4.16"
$agentUrl = "https://github.com/NousResearch/hermes-agent/archive/refs/tags/$agentVersion.zip"
$agentZip = "$InstallDir\hermes-agent.zip"

try {
    Invoke-WebRequest -Uri $agentUrl -OutFile $agentZip -UseBasicParsing
    Write-Host "  OK: Downloaded" -ForegroundColor Green
} catch {
    Write-Host "  Warning: Failed to download, using local copy if available" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[4/8] Downloading latest hermes-webui..." -ForegroundColor Yellow
$webuiVersion = "v0.50.76"
$webuiUrl = "https://github.com/nesquena/hermes-webui/archive/refs/tags/$webuiVersion.zip"
$webuiZip = "$InstallDir\hermes-webui.zip"

try {
    Invoke-WebRequest -Uri $webuiUrl -OutFile $webuiZip -UseBasicParsing
    Write-Host "  OK: Downloaded" -ForegroundColor Green
} catch {
    Write-Host "  Warning: Failed to download, using local copy if available" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[5/8] Extracting files..." -ForegroundColor Yellow

if (Test-Path $agentZip) {
    Expand-Archive -Path $agentZip -DestinationPath $InstallDir -Force
    Write-Host "  OK: hermes-agent extracted" -ForegroundColor Green
}

if (Test-Path $webuiZip) {
    Expand-Archive -Path $webuiZip -DestinationPath $InstallDir -Force
    Write-Host "  OK: hermes-webui extracted" -ForegroundColor Green
}

Write-Host ""
Write-Host "[6/8] Copying startup scripts to WSL..." -ForegroundColor Yellow

$bashScript = @"
#!/bin/bash
mkdir -p /root/hermes_logs

check_hermes_agent() {
    pgrep -f "hermes_cli.main" > /dev/null 2>&1
    return $?
}

check_webui() {
    pgrep -f "server.py" > /dev/null 2>&1
    return $?
}

start_hermes_agent() {
    echo "[$(date)] Starting hermes-agent..." >> /root/hermes_logs/autostart.log
    cd /root/.hermes/hermes-agent
    if [ ! -d "venv" ]; then
        python3 -m venv venv
    fi
    source venv/bin/activate
    pip install -e . > /root/hermes_logs/install.log 2>&1
    nohup python -m hermes_cli.main gateway run --replace > /root/hermes_logs/hermes_agent.log 2>&1 &
    echo "[$(date)] hermes-agent started with PID $!" >> /root/hermes_logs/autostart.log
}

start_webui() {
    echo "[$(date)] Starting hermes-webui..." >> /root/hermes_logs/autostart.log
    cd /mnt/c/Users/$env:USERNAME/.hermes-for-win/hermes-webui-$webuiVersion
    export HERMES_WEBUI_AGENT_DIR=/root/.hermes/hermes-agent
    export HERMES_WEBUI_PORT=8787
    if [ ! -d "venv" ]; then
        python3 -m venv venv
        source venv/bin/activate
        pip install -r requirements.txt > /root/hermes_logs/webui_install.log 2>&1
    else
        source venv/bin/activate
    fi
    nohup bash start.sh > /root/hermes_logs/hermes_webui.log 2>&1 &
    echo "[$(date)] hermes-webui started with PID $!" >> /root/hermes_logs/autostart.log
}

if ! check_hermes_agent; then
    start_hermes_agent
    sleep 5
fi

if ! check_webui; then
    start_webui
fi

echo "Done! WebUI: http://localhost:8787"
"@

$bashScript | Out-File -FilePath "$InstallDir\hermes_autostart.sh" -Encoding utf8

wsl -u root -e bash -c "cp /mnt/c/Users/$env:USERNAME/.hermes-for-win/hermes_autostart.sh /root/ && chmod +x /root/hermes_autostart.sh"
Write-Host "  OK: Script copied to WSL" -ForegroundColor Green

Write-Host ""
Write-Host "[7/8] Setting up Windows Scheduled Task..." -ForegroundColor Yellow

$taskName = "HermesForWinAutoStart"

# Remove existing task if exists
$existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existingTask) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    Write-Host "  Removed existing task" -ForegroundColor Gray
}

# Create the task
$action = New-ScheduledTaskAction -Execute "bash.exe" -Argument '-c "cd /root && bash hermes_autostart.sh >> hermes_logs/autostart.log 2>&1"' -WorkingDirectory "C:\Users\$env:USERNAME"
$trigger = New-ScheduledTaskTrigger -AtLogOn
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit ([TimeSpan]::FromMinutes(10))
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -LogonType Interactive -RunLevel Highest

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description "Auto-start hermes Agent and WebUI by hermes-for-win" | Out-Null
Write-Host "  OK: Scheduled task created" -ForegroundColor Green

Write-Host ""
Write-Host "[8/8] Starting services for the first time..." -ForegroundColor Yellow
wsl -u root -e bash -c "bash /root/hermes_autostart.sh"

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Access hermes-webui at:" -ForegroundColor Cyan
Write-Host "  http://localhost:8787" -ForegroundColor White
Write-Host ""
Write-Host "What's been set up:" -ForegroundColor Yellow
Write-Host "  - hermes Agent (WSL Ubuntu)" -ForegroundColor Gray
Write-Host "  - hermes WebUI (Windows)" -ForegroundColor Gray
Write-Host "  - Auto-start at Windows login" -ForegroundColor Gray
Write-Host "  - Background running" -ForegroundColor Gray
Write-Host ""
Write-Host "To manage services, run:" -ForegroundColor Yellow
Write-Host "  cd .trae\skills\hermes-for-win\scripts" -ForegroundColor Cyan
Write-Host "  .\check-status.ps1" -ForegroundColor Cyan
Write-Host ""
