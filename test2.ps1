$SaveName = "0009000000000001"
$Remote   = "gdrive"
$Dest     = Join-Path $env:APPDATA "app.skuza.vodka\data\7952987A\saves\$SaveName"

Write-Host "============================================================" -ForegroundColor Magenta
Write-Host "           KHOI PHUC SAVE GTA 6 VODKA TU GOOGLE DRIVE       " -ForegroundColor Magenta
Write-Host "============================================================" -ForegroundColor Magenta

if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
    Write-Host "Chua co rclone, dang cai dat..." -ForegroundColor Yellow
    winget install --id Rclone.Rclone -e --accept-package-agreements --accept-source-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [System.Environment]::GetEnvironmentVariable("Path", "User")
    if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
        Write-Host "Cai rclone that bai. Hay cai thu cong tai https://rclone.org/downloads/" -ForegroundColor Red
        Read-Host "Nhan Enter de dong"
        return
    }
}

if ((rclone listremotes) -notcontains "${Remote}:") {
    Write-Host "Chua lien ket Google Drive tren may nay. Hay chay script upload tren may nay truoc." -ForegroundColor Red
    Read-Host "Nhan Enter de dong"
    return
}

New-Item -ItemType Directory -Path $Dest -Force | Out-Null
Write-Host "Dang tai save tu Drive ve: $Dest" -ForegroundColor Cyan

rclone copy "${Remote}:SAVE/$SaveName" $Dest --progress

if ($LASTEXITCODE -eq 0) {
    Write-Host "THANH CONG! Da khoi phuc save vao: $Dest" -ForegroundColor Green
} else {
    Write-Host "That bai (ma loi $LASTEXITCODE)." -ForegroundColor Red
}

Read-Host "Nhan Enter de dong"
