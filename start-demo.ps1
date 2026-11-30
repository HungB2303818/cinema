$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function Test-PortListening([int] $port) {
    return $null -ne (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)
}

try {
    Write-Host 'Starting Cinema demo...' -ForegroundColor Cyan

    Push-Location $projectRoot
    try {
        docker compose up -d mysql
        if ($LASTEXITCODE -ne 0) {
            throw 'Khong the khoi dong MySQL. Hay mo Docker Desktop roi thu lai.'
        }
    } finally {
        Pop-Location
    }

    if (-not (Test-PortListening 8080)) {
        Start-Process powershell.exe `
            -WorkingDirectory (Join-Path $projectRoot 'backend') `
            -ArgumentList @('-NoExit', '-ExecutionPolicy', 'Bypass', '-Command', '& .\mvnw.cmd spring-boot:run')

        Write-Host 'Dang cho backend khoi dong...' -ForegroundColor Yellow
        $backendReady = $false
        for ($attempt = 1; $attempt -le 60; $attempt++) {
            Start-Sleep -Seconds 1
            if (Test-PortListening 8080) {
                $backendReady = $true
                break
            }
        }
        if (-not $backendReady) {
            throw 'Backend khong khoi dong trong 60 giay. Hay xem cua so backend de biet loi chi tiet.'
        }
    } else {
        Write-Host 'Backend dang chay san o cong 8080.' -ForegroundColor Green
    }

    if (-not (Test-PortListening 3000)) {
        Start-Process powershell.exe `
            -WorkingDirectory (Join-Path $projectRoot 'frontend') `
            -ArgumentList @('-NoExit', '-ExecutionPolicy', 'Bypass', '-Command', 'npm run dev')

        Write-Host 'Dang cho frontend khoi dong...' -ForegroundColor Yellow
        $frontendReady = $false
        for ($attempt = 1; $attempt -le 30; $attempt++) {
            Start-Sleep -Seconds 1
            if (Test-PortListening 3000) {
                $frontendReady = $true
                break
            }
        }
        if (-not $frontendReady) {
            throw 'Frontend khong khoi dong trong 30 giay. Hay xem cua so frontend de biet loi chi tiet.'
        }
    } else {
        Write-Host 'Frontend dang chay san o cong 3000.' -ForegroundColor Green
    }

    Write-Host ''
    Write-Host 'Da khoi dong MySQL, backend va frontend.' -ForegroundColor Green
    Write-Host 'Cho backend hien Started CinemaApplication, sau do mo:' -ForegroundColor Yellow
    Write-Host 'http://localhost:3000' -ForegroundColor White
} catch {
    Write-Host ''
    Write-Host 'KHONG THE KHOI DONG CINEMA:' -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    Write-Host ''
    Read-Host 'Nhan Enter de dong cua so nay'
}
