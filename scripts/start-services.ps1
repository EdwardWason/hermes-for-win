# hermes-for-win - Start Services
# Starts hermes Agent and WebUI

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  hermes-for-win - Start Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Starting hermes services..." -ForegroundColor Yellow

try {
    wsl -u root -e bash -c "bash /root/hermes_autostart.sh"
    Write-Host ""
    Write-Host "Services started successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Access WebUI at:" -ForegroundColor Cyan
    Write-Host "  http://localhost:8787" -ForegroundColor White
} catch {
    Write-Host "ERROR: Failed to start services!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

Write-Host ""
