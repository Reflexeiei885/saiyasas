[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ProgressPreference = 'SilentlyContinue'
$ErrorActionPreference = "SilentlyContinue"

# ===== INPUT =====
Write-Host "License Key : " -NoNewline -ForegroundColor White
$key = Read-Host

# ===== KeyAuth CONFIG =====
$appName  = "PWShell"
$ownerId  = "igr22xSE8H"
$version  = "1.0"
$apiUrl   = "https://keyauth.win/api/1.2/"

# ===== INIT =====
$initBody = "type=init&ver=$version&name=$appName&ownerid=$ownerId"

try {
    $initResp = Invoke-RestMethod -Uri $apiUrl -Method Post -Body $initBody -ContentType "application/x-www-form-urlencoded"
} catch {
    Write-Host "Connection failed." -ForegroundColor Red
    exit
}

if (-not $initResp.success) {
    Write-Host "Init failed." -ForegroundColor Red
    exit
}

$sessionId = $initResp.sessionid
$hwid = (Get-WmiObject Win32_ComputerSystemProduct).UUID

# ===== LICENSE CHECK =====
$licBody = "type=license&key=$([Uri]::EscapeDataString($key))&hwid=$([Uri]::EscapeDataString($hwid))&sessionid=$sessionId&name=$appName&ownerid=$ownerId"

try {
    $licResp = Invoke-RestMethod -Uri $apiUrl -Method Post -Body $licBody -ContentType "application/x-www-form-urlencoded"
} catch {
    Write-Host "Connection failed." -ForegroundColor Red
    exit
}

if (-not $licResp.success) {
    Write-Host "Invalid key." -ForegroundColor Red
    exit
}

Write-Host "[+] Login success" -ForegroundColor Green

# ===== INSTALL =====
$lghubPath = "C:\Program Files\LGHUB"

if (-not (Test-Path $lghubPath)) {
    Write-Host "Logitech G HUB not found" -ForegroundColor Red
    exit
}

$dest = Join-Path $lghubPath "version.dll"

# ปิดโปรแกรมก่อน
Get-Process lghub* -ErrorAction SilentlyContinue | Stop-Process -Force

Start-Sleep -Milliseconds 500

# ลบของเก่า
if (Test-Path $dest) {
    Remove-Item $dest -Force
}

# โหลดไฟล์
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Reflexeiei885/saiyasas/refs/heads/main/version.dll" -OutFile $dest | Out-Null

Write-Host "[+] Installed successfully" -ForegroundColor Green
Write-Host "Path: $dest" -ForegroundColor Gray
