$RouteFile = "vpn_routes.txt"
$VpnContainer = "vpn2"
$MaxRetries = 10
$SleepInterval = 2

Write-Host "🔍 Получаем IP-адрес контейнера $VpnContainer..."

for ($i = 1; $i -le $MaxRetries; $i++) {
    $VpnIP = docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $VpnContainer
    if ($VpnIP) {
        Write-Host "✅ IP-адрес контейнера: $VpnIP"
        break
    }
    Write-Host "⏳ Ожидание IP ($i/$MaxRetries)..."
    Start-Sleep -Seconds $SleepInterval
}

if (-not $VpnIP) {
    Write-Host "❌ Не удалось получить IP контейнера $VpnContainer"
    exit 1
}

Write-Host "📄 Чтение маршрутов из $RouteFile..."

Get-Content $RouteFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -eq "" -or $line.StartsWith("#")) { return }

    if ($line -match "[a-zA-Z]") {
        try {
            $resolved = [System.Net.Dns]::GetHostAddresses($line)[0].IPAddressToString
            $target = $resolved
            Write-Host "🌐 $line → $resolved"
        } catch {
            Write-Host "⚠️ Не удалось резолвить $line"
            return
        }
    } else {
        $target = $line
    }

    $existing = route print | Select-String $target
    if ($existing) {
        Write-Host "🔁 Маршрут уже существует: $target"
    } else {
        Write-Host "➕ Добавляю маршрут: $target → $VpnIP"
        route add $target mask 255.255.255.255 $VpnIP
    }
}

Write-Host "✅ Все маршруты применены."
