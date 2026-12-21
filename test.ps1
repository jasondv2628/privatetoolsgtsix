function Show-Banner {
    Clear-Host
    Write-Host "============================================================" -ForegroundColor Magenta
    Write-Host "                                                            " -ForegroundColor Magenta
    Write-Host "           CONG CU SAO LUU SAVE GTA 6 VODKA                 " -ForegroundColor Magenta
    Write-Host "                                                            " -ForegroundColor Magenta
    Write-Host "============================================================" -ForegroundColor Magenta
    Write-Host ""
}

function Refresh-Path {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [System.Environment]::GetEnvironmentVariable("Path", "User")
}

function Main {
    # ===== Cau hinh =====
    $GameDataRoot = Join-Path $env:APPDATA "app.skuza.vodka\data"
    $SaveName     = "0009000000000001"
    $DriveFolder  = "SAVE"
    $Remote       = "gdrive"

    Show-Banner

    # 1. Quet cac thu muc profile trong data, tim data\<bat ky>\saves\0009000000000001
    Write-Host "[1/5] Dang tim thu muc save..." -ForegroundColor Cyan
    $found = @()
    if (Test-Path $GameDataRoot) {
        $found = @(Get-ChildItem -Path $GameDataRoot -Directory -ErrorAction SilentlyContinue |
            ForEach-Object {
                $candidate = Join-Path $_.FullName "saves\$SaveName"
                if (Test-Path $candidate) {
                    [PSCustomObject]@{ ProfileId = $_.Name; Path = $candidate }
                }
            })
    }

    if ($found.Count -eq 0) {
        Write-Host "Khong tim thay thu muc save game, ban co chac da luu thu cong trong GTA6 chua?" -ForegroundColor Red
        Write-Host "Duong dan da kiem tra: $GameDataRoot" -ForegroundColor DarkGray
        return
    }
    Write-Host "      Tim thay $($found.Count) thu muc save." -ForegroundColor Green

    # 2. Cai rclone neu chua co
    Write-Host "[2/5] Kiem tra rclone..." -ForegroundColor Cyan
    if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
        Write-Host "      Chua co rclone, dang cai dat..." -ForegroundColor Yellow
        winget install --id Rclone.Rclone -e --accept-package-agreements --accept-source-agreements
        Refresh-Path
        if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
            Write-Host "Cai rclone that bai. Hay tu tai va cai dat tai https://rclone.org/downloads/" -ForegroundColor Red
            return
        }
    }
    Write-Host "      rclone san sang." -ForegroundColor Green

    # 3. Lien ket Google Drive (nhap Client ID/Secret cua ban)
    Write-Host "[3/5] Kiem tra ket noi Google Drive..." -ForegroundColor Cyan
    $remotes = rclone listremotes
    if ($remotes -notcontains "${Remote}:") {
        Write-Host ""
        Write-Host "      Nhap Client ID va Client Secret lay tu file JSON tren Google Cloud." -ForegroundColor White
        $ClientId     = Read-Host "      Client ID"
        $ClientSecret = Read-Host "      Client Secret"

        if ([string]::IsNullOrWhiteSpace($ClientId) -or [string]::IsNullOrWhiteSpace($ClientSecret)) {
            Write-Host "Ban chua nhap Client ID hoac Client Secret." -ForegroundColor Red
            return
        }

        Write-Host "      Trinh duyet se mo de ban dang nhap tai khoan Google, vui long cho..." -ForegroundColor Yellow
        rclone config create $Remote drive client_id=$ClientId client_secret=$ClientSecret scope=drive.file config_is_local=true
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Lien ket Google Drive that bai." -ForegroundColor Red
            return
        }
    }
    Write-Host "      Da ket noi Google Drive." -ForegroundColor Green

    # 4. Tao thu muc SAVE tren My Drive
    Write-Host "[4/5] Tao thu muc $DriveFolder tren My Drive (neu chua co)..." -ForegroundColor Cyan
    rclone mkdir "${Remote}:$DriveFolder"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Khong truy cap duoc Google Drive. Hay kiem tra lai dang nhap." -ForegroundColor Red
        return
    }

    # 5. Upload
    Write-Host "[5/5] Dang upload..." -ForegroundColor Cyan
    $ok = $true
    foreach ($item in $found) {
        if ($found.Count -eq 1) {
            $dest  = "${Remote}:$DriveFolder/$SaveName"
            $label = "My Drive/$DriveFolder/$SaveName"
        } else {
            $dest  = "${Remote}:$DriveFolder/$($item.ProfileId)/$SaveName"
            $label = "My Drive/$DriveFolder/$($item.ProfileId)/$SaveName"
        }

        Write-Host "      Dang upload $($item.Path) ..." -ForegroundColor Cyan
        rclone copy $item.Path $dest --progress
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "THANH CONG! Da upload tai: $label" -ForegroundColor Green
        } else {
            Write-Host "Upload that bai (ma loi $LASTEXITCODE): $label" -ForegroundColor Red
            $ok = $false
        }
    }

    if (-not $ok) { Write-Host "Co loi xay ra trong qua trinh upload." -ForegroundColor Red }
}

Main
Write-Host ""
Read-Host "Nhan Enter de dong"