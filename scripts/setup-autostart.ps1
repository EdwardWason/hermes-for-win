# hermes-for-win - Setup Auto-Start
# Configures Windows Scheduled Task for auto-starting hermes

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - Setup Auto-Start" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$taskName = "HermesForWinAutoStart"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "[1/4] Checking if task already exists..." -ForegroundColor Yellow

$existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existingTask) {
    Write-Host "  Task already exists. Removing..." -ForegroundColor Gray
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
}

Write-Host ""
Write-Host "[2/4] Creating Scheduled Task..." -ForegroundColor Yellow

$action = New-ScheduledTaskAction -Execute "bash.exe" -Argument '-c "cd /root && bash hermes_autostart.sh >> hermes_logs/autostart.log 2>&1"' -WorkingDirectory "C:\Users\$env:USERNAME"
$trigger = New-ScheduledTaskTrigger -AtLogOn
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit ([TimeSpan]::FromMinutes(10))
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERNAME" -LogonType Interactive -RunLevel Highest

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Description "Auto-start hermes Agent and WebUI by hermes-for-win" | Out-Null

Write-Host "  OK: Task created" -ForegroundColor Green

Write-Host ""
Write-Host "[3/4] Testing the task..." -ForegroundColor Yellow

try {
    Start-ScheduledTask -TaskName $taskName
    Start-Sleep -Seconds 3
    Write-Host "  OK: Task executed" -ForegroundColor Green
} catch {
    Write-Host "  WARNING: Could not start task automatically" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "[4/4] Verifying setup..." -ForegroundColor Yellow

$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task) {
    Write-Host "  Task Name: $($task.TaskName)" -ForegroundColor Gray
    Write-Host "  State:     $($task.State)" -ForegroundColor Gray
    Write-Host "  Trigger:   At logon" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "hermes will now start automatically when you log in!" -ForegroundColor Cyan
Write-Host ""
Write-Host "To manually start now:" -ForegroundColor Yellow
Write-Host "  cd .trae\skills\hermes-for-win\scripts" -ForegroundColor Gray
Write-Host "  .\start-services.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "To disable auto-start:" -ForegroundColor Yellow
Write-Host "  Unregister-ScheduledTask -TaskName HermesForWinAutoStart -Confirm:`$false" -ForegroundColor Gray
Write-Host ""
