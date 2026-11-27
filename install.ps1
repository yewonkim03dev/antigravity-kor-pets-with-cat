param(
    [string]$Lang = "ko",
    [string]$Skin = "hyuji",
    [switch]$NoCat,
    [switch]$KeepAccessory
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PluginDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\antigravity-pet"
$UserPetsDir = Join-Path $env:USERPROFILE ".antigravity-pet\pets"
$HyujiSrc = Join-Path $ScriptDir "pets\hyuji"

Write-Host "[1/5] Checking Antigravity Pet plugin at $PluginDir..."
if (-not (Test-Path (Join-Path $PluginDir ".git"))) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $PluginDir) | Out-Null
    git clone https://github.com/Wlaeg/antigravity-pet.git $PluginDir
} else {
    Write-Host "  -> Existing plugin repository found."
}

if (-not $NoCat) {
    Write-Host "[2/5] Installing Hyuji cat pet (eye-tracking aligned) to $UserPetsDir\hyuji..."
    $Dest = Join-Path $UserPetsDir "hyuji"
    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
    Copy-Item (Join-Path $HyujiSrc "pet.json") (Join-Path $Dest "pet.json") -Force
    Copy-Item (Join-Path $HyujiSrc "spritesheet.png") (Join-Path $Dest "spritesheet.png") -Force
} else {
    Write-Host "[2/5] Skipping Hyuji cat pet (-NoCat)."
}

Write-Host "[3/5] Building and launching AntigravityPet.exe (Windows already includes 11-locale Korean support)..."
Push-Location $PluginDir
try {
    & (Join-Path $PluginDir "build.ps1") -Launch
} finally {
    Pop-Location
}

Write-Host "[4/5] Waiting for Antigravity Pet local bridge (127.0.0.1:47821)..."
$ready = $false
for ($i = 0; $i -lt 30; $i++) {
    try {
        $null = Invoke-RestMethod -Uri "http://127.0.0.1:47821/health" -TimeoutSec 1
        $ready = $true
        break
    } catch {
        Start-Sleep -Milliseconds 300
    }
}
if (-not $ready) {
    throw "AntigravityPet did not respond on http://127.0.0.1:47821/health"
}

Write-Host "[5/5] Applying language ($Lang) and reloading pet packs..."
Invoke-RestMethod -Uri "http://127.0.0.1:47821/reload" -Method Post -Body "{}" -ContentType "application/json" | Out-Null
Invoke-RestMethod -Uri "http://127.0.0.1:47821/control" -Method Post -Body (@{ action = "language"; value = $Lang } | ConvertTo-Json -Compress) -ContentType "application/json" | Out-Null
if (-not $NoCat) {
    Invoke-RestMethod -Uri "http://127.0.0.1:47821/skin" -Method Post -Body (@{ skin = $Skin } | ConvertTo-Json -Compress) -ContentType "application/json" | Out-Null
    if (-not $KeepAccessory) {
        Invoke-RestMethod -Uri "http://127.0.0.1:47821/control" -Method Post -Body '{"action":"accessory","value":"none"}' -ContentType "application/json" | Out-Null
    }
}

$health = Invoke-RestMethod -Uri "http://127.0.0.1:47821/health"
[PSCustomObject]@{
    ok                = $health.ok
    skin              = $health.skin
    displayName       = $health.displayName
    language          = $health.language
    effectiveLanguage = $health.effectiveLanguage
    accessory         = $health.accessory
    eyeFollow         = $health.eyeFollow
    visible           = $health.visible
} | ConvertTo-Json

Write-Host ""
Write-Host "Setup complete! Toggle pet visibility anytime with: Win + Alt + P"
Write-Host "Restart Antigravity once so lifecycle hooks (antigravity-pet-sync) take effect."
