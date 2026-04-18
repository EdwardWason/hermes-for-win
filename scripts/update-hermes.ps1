# hermes-for-win - Auto Update Script
# Checks for and applies updates to hermes Agent and WebUI

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - Update Manager" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ErrorActionPreference = "Stop"
$InstallDir = "$env:USERPROFILE\.hermes-for-win"

Write-Host "[1/6] Checking for updates..." -ForegroundColor Yellow

Write-Host "  Fetching latest hermes-agent version..." -ForegroundColor Gray
try {
    $agentReleases = Invoke-RestMethod -Uri "https://api.github.com/repos/NousResearch/hermes-agent/releases/latest"
    $latestAgentVersion = $agentReleases.tag_name
    Write-Host "  Latest hermes-agent: $latestAgentVersion" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Could not check hermes-agent version" -ForegroundColor Yellow
    $latestAgentVersion = $null
}

Write-Host "  Fetching latest hermes-webui version..." -ForegroundColor Gray
try {
    $webuiReleases = Invoke-RestMethod -Uri "https://api.github.com/repos/nesquena/hermes-webui/releases/latest"
    $latestWebuiVersion = $webuiReleases.tag_name
    Write-Host "  Latest hermes-webui: $latestWebuiVersion" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Could not check hermes-webui version" -ForegroundColor Yellow
    $latestWebuiVersion = $null
}

Write-Host ""
Write-Host "[2/6] Checking installed versions..." -ForegroundColor Yellow

$agentDir = Get-ChildItem -Path $InstallDir -Directory -Filter "hermes-agent-*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$webuiDir = Get-ChildItem -Path $InstallDir -Directory -Filter "hermes-webui-*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

$currentAgentVersion = if ($agentDir) { $agentDir.Name.Replace("hermes-agent-", "") } else { "unknown" }
$currentWebuiVersion = if ($webuiDir) { $webuiDir.Name.Replace("hermes-webui-", "") } else { "unknown" }

Write-Host "  Installed hermes-agent: $currentAgentVersion" -ForegroundColor Gray
Write-Host "  Installed hermes-webui: $currentWebuiVersion" -ForegroundColor Gray

Write-Host ""
$needsUpdate = $false

if ($latestAgentVersion -and ($latestAgentVersion -ne $currentAgentVersion)) {
    Write-Host "  hermes-agent needs update!" -ForegroundColor Yellow
    $needsUpdate = $true
}

if ($latestWebuiVersion -and ($latestWebuiVersion -ne $currentWebuiVersion)) {
    Write-Host "  hermes-webui needs update!" -ForegroundColor Yellow
    $needsUpdate = $true
}

if (-not $needsUpdate) {
    Write-Host "  Already up to date!" -ForegroundColor Green
    Write-Host ""
    exit 0
}

Write-Host ""
Write-Host "[3/6] Stopping services..." -ForegroundColor Yellow

try {
    wsl -u root -e bash -c "pkill -f 'hermes_cli.main' 2>/dev/null || true; pkill -f 'server.py' 2>/dev/null || true"
    Start-Sleep -Seconds 2
    Write-Host "  OK: Services stopped" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Failed to stop all services" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[4/6] Backing up current installation..." -ForegroundColor Yellow

$backupDir = "$InstallDir\backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

if ($agentDir) {
    Move-Item -Path $agentDir.FullName -Destination $backupDir
    Write-Host "  OK: hermes-agent backed up" -ForegroundColor Green
}

if ($webuiDir) {
    Move-Item -Path $webuiDir.FullName -Destination $backupDir
    Write-Host "  OK: hermes-webui backed up" -ForegroundColor Green
}

Write-Host ""
Write-Host "[5/6] Downloading and extracting updates..." -ForegroundColor Yellow

if ($latestAgentVersion) {
    Write-Host "  Downloading hermes-agent $latestAgentVersion..." -ForegroundColor Gray
    $agentUrl = "https://github.com/NousResearch/hermes-agent/archive/refs/tags/$latestAgentVersion.zip"
    $agentZip = "$InstallDir\hermes-agent-update.zip"
    
    try {
        Invoke-WebRequest -Uri $agentUrl -OutFile $agentZip -UseBasicParsing
        Expand-Archive -Path $agentZip -DestinationPath $InstallDir -Force
        Remove-Item -Path $agentZip -Force
        Write-Host "  OK: hermes-agent updated" -ForegroundColor Green
    } catch {
        Write-Host "  ERROR: Failed to update hermes-agent!" -ForegroundColor Red
    }
}

if ($latestWebuiVersion) {
    Write-Host "  Downloading hermes-webui $latestWebuiVersion..." -ForegroundColor Gray
    $webuiUrl = "https://github.com/nesquena/hermes-webui/archive/refs/tags/$latestWebuiVersion.zip"
    $webuiZip = "$InstallDir\hermes-webui-update.zip"
    
    try {
        Invoke-WebRequest -Uri $webuiUrl -OutFile $webuiZip -UseBasicParsing
        Expand-Archive -Path $webuiZip -DestinationPath $InstallDir -Force
        Remove-Item -Path $webuiZip -Force
        Write-Host "  OK: hermes-webui updated" -ForegroundColor Green
    } catch {
        Write-Host "  ERROR: Failed to update hermes-webui!" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "[6/6] Starting updated services..." -ForegroundColor Yellow

try {
    wsl -u root -e bash -c "bash /root/hermes_autostart.sh"
    Write-Host "  OK: Services started" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: Failed to start services!" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Update Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "New versions:" -ForegroundColor Yellow
if ($latestAgentVersion) { Write-Host "  hermes-agent: $latestAgentVersion" -ForegroundColor Gray }
if ($latestWebuiVersion) { Write-Host "  hermes-webui: $latestWebuiVersion" -ForegroundColor Gray }
Write-Host ""
Write-Host "Backup location:" -ForegroundColor Yellow
Write-Host "  $backupDir" -ForegroundColor Gray
Write-Host ""
Write-Host "Access WebUI:" -ForegroundColor Cyan
Write-Host "  http://localhost:8787" -ForegroundColor White
Write-Host ""
