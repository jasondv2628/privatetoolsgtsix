$SaveName = "0009000000000001"
$Remote   = "gdrive"
$Dest     = Join-Path $env:APPDATA "app.skuza.vodka\data\7952987A\saves\$SaveName"

Write-Host "============================================================" -ForegroundColor Magenta
Write-Host "           KHOI PHUC SAVE GTA 6 VODKA TU GOOGLE DRIVE       " -ForegroundColor Magenta
Write-Host "============================================================" -ForegroundColor Magenta

# 1. Cai rclone neu chua co
if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
    Write-Host "[1/4] Chua co rclone, dang cai dat..." -ForegroundColor Yellow
    winget install --id Rclone.Rclone -e --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [System.Environment]::GetEnvironmentVariable("Path", "User")
    if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
        Write-Host "Cai rclone that bai. Hay tai thu cong tai https://rclone.org/downloads/" -ForegroundColor Red
        Read-Host "Nhan Enter de dong"
        return
    }
}

# 2. Lien ket Google Drive neu chua co (mo trinh duyet de dang nhap Gmail)
Write-Host "[2/4] Kiem tra ket noi Google Drive..." -ForegroundColor Cyan
$needAuth = $true
if ((rclone listremotes) -contains "${Remote}:") {
    rclone lsd "${Remote}:" *> $null
    if ($LASTEXITCODE -eq 0) {
        $needAuth = $false
    } else {
        Write-Host "      Remote cu bi loi, dang xoa de tao lai..." -ForegroundColor Yellow
        rclone config delete $Remote | Out-Null
    }
}

if ($needAuth) {
    Write-Host ""
    Write-Host "      Nhap Client ID va Client Secret lay tu file JSON tren Google Cloud." -ForegroundColor White
    $ClientId     = Read-Host "      Client ID"
    $ClientSecret = Read-Host "      Client Secret"
    if ([string]::IsNullOrWhiteSpace($ClientId) -or [string]::IsNullOrWhiteSpace($ClientSecret)) {
        Write-Host "Ban chua nhap Client ID hoac Client Secret." -ForegroundColor Red
        Read-Host "Nhan Enter de dong"
        return
    }
    Write-Host "      Trinh duyet se mo de ban dang nhap Gmail, vui long cho..." -ForegroundColor Yellow
    rclone config create $Remote drive client_id=$ClientId client_secret=$ClientSecret scope=drive.file config_is_local=true
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Lien ket Google Drive that bai." -ForegroundColor Red
        Read-Host "Nhan Enter de dong"
        return
    }
}
Write-Host "      Da ket noi Google Drive." -ForegroundColor Green

# 3. Kiem tra ban save tren Drive
Write-Host "[3/4] Kiem tra save tren Drive..." -ForegroundColor Cyan
rclone lsf "${Remote}:SAVE/$SaveName" *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Khong tim thay save tren Drive tai: My Drive/SAVE/$SaveName" -ForegroundColor Red
    Read-Host "Nhan Enter de dong"
    return
}

# 4. Tai ve
New-Item -ItemType Directory -Path $Dest -Force | Out-Null
Write-Host "[4/4] Dang tai save ve: $Dest" -ForegroundColor Cyan
rclone copy "${Remote}:SAVE/$SaveName" $Dest --progress

if ($LASTEXITCODE -eq 0) {
    Write-Host "THANH CONG! Da khoi phuc save vao: $Dest" -ForegroundColor Green
} else {
    Write-Host "That bai (ma loi $LASTEXITCODE)." -ForegroundColor Red
}

Read-Host "Nhan Enter de dong"
