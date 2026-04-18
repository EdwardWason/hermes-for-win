# hermes-for-win - Check Service Status
# Checks if hermes Agent and WebUI are running

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - Service Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ErrorActionPreference = "Continue"

Write-Host "[1/3] Checking WSL status..." -ForegroundColor Yellow

try {
    $wslStatus = wsl -l -v 2>&1
    Write-Host "  OK: WSL is running" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: WSL is not running!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[2/3] Checking hermes processes..." -ForegroundColor Yellow

try {
    $processes = wsl -u root -e bash -c "export TERM=xterm; ps aux | grep -E 'hermes|server.py' | grep -v grep" 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  Running processes:" -ForegroundColor Green
        Write-Host $processes -ForegroundColor Gray
    } else {
        Write-Host "  No hermes processes running!" -ForegroundColor Red
    }
} catch {
    Write-Host "  ERROR: Failed to check processes" -ForegroundColor Red
}

Write-Host ""
Write-Host "[3/3] Checking Windows Scheduled Task..." -ForegroundColor Yellow

try {
    $task = Get-ScheduledTask -TaskName "HermesForWinAutoStart" -ErrorAction SilentlyContinue
    if ($task) {
        Write-Host "  OK: Task exists - $($task.State)" -ForegroundColor Green
        if ($task.State -eq "Ready") {
            Write-Host "  Status: Ready to run at next logon" -ForegroundColor Gray
        } elseif ($task.State -eq "Running") {
            Write-Host "  Status: Currently running" -ForegroundColor Gray
        }
    } else {
        Write-Host "  WARNING: Auto-start task not found!" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ERROR: Failed to check scheduled task" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  WebUI Access" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Local: http://localhost:8787" -ForegroundColor White
Write-Host ""
Write-Host "To view logs:" -ForegroundColor Yellow
Write-Host "  wsl -u root -e bash -c 'tail -f /root/hermes_logs/hermes_agent.log'" -ForegroundColor Gray
Write-Host "  wsl -u root -e bash -c 'tail -f /root/hermes_logs/hermes_webui.log'" -ForegroundColor Gray
Write-Host ""
