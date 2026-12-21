function Main {
    # ===== Cau hinh =====
    $GameDataRoot = Join-Path $env:APPDATA "app.skuza.vodka\data"
    $SaveName     = "0009000000000001"
    $DriveFolder  = "SAVE"
    $Remote       = "gdrive"
    $BackupRoot   = Join-Path $env:USERPROFILE "Desktop\save-backup-truoc-khi-restore"

    Write-Host "============================================================" -ForegroundColor Magenta
    Write-Host "           KHOI PHUC SAVE GTA 6 VODKA TU GOOGLE DRIVE       " -ForegroundColor Magenta
    Write-Host "============================================================" -ForegroundColor Magenta
    Write-Host ""

    # 1. Kiem tra rclone va remote
    if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
        Write-Host "Chua co rclone. Hay chay script upload truoc de cai dat." -ForegroundColor Red
        return
    }
    if ((rclone listremotes) -notcontains "${Remote}:") {
        Write-Host "Chua lien ket Google Drive. Hay chay script upload truoc." -ForegroundColor Red
        return
    }

    # 2. Kiem tra ban save tren Drive
    Write-Host "[1/4] Kiem tra save tren Google Drive..." -ForegroundColor Cyan
    rclone lsf "${Remote}:$DriveFolder/$SaveName" *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Khong tim thay ban save tren Drive tai: My Drive/$DriveFolder/$SaveName" -ForegroundColor Red
        return
    }

    # 3. Tim thu muc profile tren may
    Write-Host "[2/4] Tim thu muc profile trong may..." -ForegroundColor Cyan
    $profiles = @()
    if (Test-Path $GameDataRoot) {
        $profiles = @(Get-ChildItem -Path $GameDataRoot -Directory -ErrorAction SilentlyContinue)
    }
    if ($profiles.Count -eq 0) {
        Write-Host "Khong tim thay thu muc profile nao trong: $GameDataRoot" -ForegroundColor Red
        Write-Host "Hay vao game, dang nhap va luu thu cong mot lan truoc." -ForegroundColor Yellow
        return
    }

    # Neu co nhieu profile thi hoi chon
    if ($profiles.Count -eq 1) {
        $profile = $profiles[0]
    } else {
        Write-Host "Tim thay nhieu profile:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $profiles.Count; $i++) {
            Write-Host "  [$i] $($profiles[$i].Name)"
        }
        $choice = Read-Host "Nhap so thu tu profile muon khoi phuc"
        if ($choice -notmatch '^\d+$' -or [int]$choice -ge $profiles.Count) {
            Write-Host "Lua chon khong hop le." -ForegroundColor Red
            return
        }
        $profile = $profiles[[int]$choice]
    }

    $localSave = Join-Path $profile.FullName "saves\$SaveName"

    # 4. Sao luu ban hien tai truoc khi ghi de
    if (Test-Path $localSave) {
        $stamp  = Get-Date -Format "yyyyMMdd-HHmmss"
        $backup = Join-Path $BackupRoot "$stamp"
        Write-Host "[3/4] Sao luu ban hien tai vao: $backup" -ForegroundColor Cyan
        New-Item -ItemType Directory -Path $backup -Force | Out-Null
        Copy-Item -Path $localSave -Destination $backup -Recurse -Force
    } else {
        Write-Host "[3/4] Chua co save tren may, se tao moi." -ForegroundColor Yellow
    }

    # 5. Tai ve
    Write-Host "[4/4] Dang tai save tu Drive ve may..." -ForegroundColor Cyan
    rclone copy "${Remote}:$DriveFolder/$SaveName" $localSave --progress
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "THANH CONG! Da khoi phuc save vao: $localSave" -ForegroundColor Green
    } else {
        Write-Host "Khoi phuc that bai (ma loi $LASTEXITCODE)." -ForegroundColor Red
    }
}

Main
Write-Host ""
Read-Host "Nhan Enter de dong"
