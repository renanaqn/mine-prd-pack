# ============================================================
#  Mine PRD 2.0 - montagem do pack (packwiz) - NeoForge 1.21.1
#  Rodar no PowerShell, dentro da pasta onde o pack vai ficar.
#  Uso:  powershell -ExecutionPolicy Bypass -File .\montar-pack.ps1
# ============================================================

$ErrorActionPreference = "Continue"
$log = Join-Path $PWD "falhas.txt"
if (Test-Path $log) { Remove-Item $log }

function Check-Cmd($name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# ---------- 1. Pre-requisitos ----------
if (-not (Check-Cmd "packwiz")) {
    if (-not (Check-Cmd "go")) {
        Write-Host "Instalando Go (necessario para instalar o packwiz)..." -ForegroundColor Yellow
        winget install --id GoLang.Go -e --accept-source-agreements --accept-package-agreements
        $env:Path += ";C:\Program Files\Go\bin"
    }
    Write-Host "Instalando packwiz..." -ForegroundColor Yellow
    go install github.com/packwiz/packwiz@latest
    $env:Path += ";$env:USERPROFILE\go\bin"
}
if (-not (Check-Cmd "java")) {
    Write-Host "Java nao encontrado. Instalando Java 21 (Temurin)..." -ForegroundColor Yellow
    winget install --id EclipseAdoptium.Temurin.21.JDK -e --accept-source-agreements --accept-package-agreements
    Write-Host "Feche e abra o PowerShell e rode o script de novo." -ForegroundColor Red
    exit
}

# ---------- 2. Criar o pack ----------
if (-not (Test-Path "pack.toml")) {
    packwiz init --name "Mine PRD" --author "Renan" --version "0.1.0" `
        --mc-version 1.21.1 --modloader neoforge --neoforge-latest
}

function Add-MR($slug) {
    Write-Host "-> Modrinth: $slug" -ForegroundColor Cyan
    packwiz -y modrinth add $slug
    if ($LASTEXITCODE -ne 0) { Add-Content $log "MODRINTH  $slug" }
}
function Add-CF($slug) {
    Write-Host "-> CurseForge: $slug" -ForegroundColor Cyan
    packwiz -y curseforge add $slug
    if ($LASTEXITCODE -ne 0) { Add-Content $log "CURSEFORGE  $slug" }
}

# ---------- 3. Aventura ----------
Add-CF "ftb-quests-forge"
Add-CF "ftb-teams-forge"
Add-MR "eternal-starlight"
Add-MR "terralith"
Add-MR "yungs-better-dungeons"
Add-MR "yungs-better-strongholds"
Add-MR "yungs-better-mineshafts"
Add-MR "yungs-extras"
Add-MR "structurify"
Add-MR "towns-and-towers"
Add-MR "structory"
Add-MR "lootr"
Add-MR "artifacts"
Add-MR "simply-swords"
Add-MR "immersive-armors"
Add-MR "waystones"
Add-CF "born-in-chaos"
Add-CF "chaos-moon-2"
Add-MR "illager-invasion"

# ---------- 4. Cozy ----------
Add-MR "lets-do-farm-charm"
Add-MR "lets-do-vinery"
Add-MR "lets-do-bakery-farmcharm-compat"
Add-MR "lets-do-brewery-farmcharm-compat"
Add-MR "lets-do-beachparty"
Add-MR "lets-do-herbalbrews"
Add-MR "handcrafted"
Add-MR "macaws-roofs"
Add-MR "macaws-windows"
Add-MR "macaws-doors"
Add-MR "macaws-fences-and-walls"
Add-MR "macaws-paths-and-pavings"
Add-MR "comforts"

# ---------- 5. Imersao, QoL e social ----------
Add-MR "ambientsounds"
Add-MR "advancement-plaques"
Add-MR "xaeros-minimap"
Add-MR "xaeros-world-map"
Add-MR "jei"
Add-MR "jade"
Add-MR "appleskin"
Add-MR "gravestone-mod"
Add-MR "fallingtree"
Add-MR "rightclickharvest"
Add-MR "travelersbackpack"
Add-MR "inventory-profiles-next"
Add-MR "better-third-person"
Add-MR "connectivity"
Add-MR "emotecraft"

# ---------- 6. Desempenho ----------
Add-MR "sodium"
Add-MR "lithium"
Add-MR "ferrite-core"
Add-MR "modernfix"
Add-MR "immediatelyfast"
Add-MR "entityculling"
Add-MR "clumps"
Add-MR "neruina"
Add-MR "spark"
Add-MR "chunky"

packwiz refresh

Write-Host ""
Write-Host "==================================================" -ForegroundColor Green
Write-Host " Parte automatica concluida." -ForegroundColor Green
Write-Host " Agora adicione os mods da lista MANUAL do LEIA-ME" -ForegroundColor Green
Write-Host " (busca interativa: escolha o numero certo)." -ForegroundColor Green
if (Test-Path $log) {
    Write-Host " Alguns nao entraram, veja falhas.txt:" -ForegroundColor Red
    Get-Content $log
}
Write-Host "==================================================" -ForegroundColor Green
