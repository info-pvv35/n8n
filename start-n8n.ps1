# start-n8n.ps1
Write-Host "Starting n8n with Ngrok..." -ForegroundColor Green

# Запускаем ngrok
Write-Host "Starting ngrok..." -ForegroundColor Yellow
docker-compose up -d ngrok

# Ждем запуска ngrok
Write-Host "Waiting for ngrok to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Получаем URL ngrok
try {
    $response = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -ErrorAction Stop
    $ngrokUrl = $response.tunnels[0].public_url
    Write-Host "Detected Ngrok URL: $ngrokUrl" -ForegroundColor Green
}
catch {
    Write-Host "Error getting ngrok URL: $_" -ForegroundColor Red
    Write-Host "Trying alternative method..." -ForegroundColor Yellow
    
    # Альтернативный способ через curl
    $ngrokUrl = & docker-compose logs ngrok | Select-String "url=https://" | Select-Object -First 1
    if ($ngrokUrl) {
        $ngrokUrl = $ngrokUrl -replace ".*url=(https://[^ ]+).*", '$1'
        Write-Host "Detected Ngrok URL (from logs): $ngrokUrl" -ForegroundColor Green
    } else {
        Write-Host "Could not detect ngrok URL. Please check ngrok logs manually." -ForegroundColor Red
        exit 1
    }
}

# Обновляем docker-compose.yml
Write-Host "Updating docker-compose.yml with new URL..." -ForegroundColor Yellow
$composeContent = Get-Content -Path "docker-compose.yml" -Raw
$newComposeContent = $composeContent -replace 'WEBHOOK_URL: .*', "WEBHOOK_URL: $ngrokUrl/"
Set-Content -Path "docker-compose.yml" -Value $newComposeContent

# Перезапускаем n8n
Write-Host "Restarting n8n with new webhook URL..." -ForegroundColor Yellow
docker-compose up -d n8n

Write-Host "`nSetup complete!" -ForegroundColor Green
Write-Host "Webhook URL: $ngrokUrl" -ForegroundColor Cyan
Write-Host "n8n UI: http://localhost:5678" -ForegroundColor Cyan
Write-Host "Ngrok UI: http://localhost:4040" -ForegroundColor Cyan