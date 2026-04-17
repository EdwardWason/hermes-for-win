# hermes-for-win - Stop Services
# Stops hermes Agent and WebUI

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - Stop Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Stopping hermes services..." -ForegroundColor Yellow

try {
    wsl -u root -e bash -c "pkill -f 'hermes_cli.main' 2>/dev/null || true; pkill -f 'server.py' 2>/dev/null || true; pkill -f 'start.sh' 2>/dev/null || true"
    Start-Sleep -Seconds 2
    
    Write-Host ""
    Write-Host "Services stopped successfully!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to stop services!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Write-Host ""
