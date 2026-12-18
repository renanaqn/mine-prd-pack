# ============================================================
#  Mine PRD 2.0 - baixa os mods de verdade e gera o zip dos jogadores
#  Rodar na MESMA pasta do pack (onde esta o pack.toml),
#  depois que o montar-pack.ps1 e a lista manual estiverem prontos.
# ============================================================

$ErrorActionPreference = "Stop"
$saida = Join-Path $PWD "_cliente"
$boot  = Join-Path $PWD "packwiz-installer-bootstrap.jar"

if (-not (Test-Path $boot)) {
    Write-Host "Baixando packwiz-installer-bootstrap..." -ForegroundColor Yellow
    Invoke-WebRequest "https://github.com/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar" -OutFile $boot
}

packwiz refresh

# Sobe um servidor local com o pack (http://localhost:8080/pack.toml)
$serve = Start-Process packwiz -ArgumentList "serve" -PassThru -WindowStyle Minimized
Start-Sleep -Seconds 3

try {
    if (Test-Path $saida) { Remove-Item $saida -Recurse -Force }
    New-Item -ItemType Directory $saida | Out-Null
    Push-Location $saida
    # -s client = mods de cliente + mods dos dois lados (nao pega os so de servidor)
    java -jar $boot -g -s client "http://localhost:8080/pack.toml"
    Pop-Location
} finally {
    Stop-Process -Id $serve.Id -Force
}

$versao = (Select-String -Path "pack.toml" -Pattern '^version = "(.*)"').Matches[0].Groups[1].Value
$zip = Join-Path $PWD ("MinePRD-" + $versao + ".zip")
if (Test-Path $zip) { Remove-Item $zip }
$itens = @()
foreach ($p in "mods","config") { if (Test-Path (Join-Path $saida $p)) { $itens += (Join-Path $saida $p) } }
Compress-Archive -Path $itens -DestinationPath $zip

$neo = (Select-String -Path "pack.toml" -Pattern '^neoforge = "(.*)"').Matches[0].Groups[1].Value
Write-Host ""
Write-Host "Pronto: $zip" -ForegroundColor Green
Write-Host "Versao do NeoForge para o site: $neo" -ForegroundColor Green
Write-Host "Quantidade de mods: $((Get-ChildItem (Join-Path $saida 'mods') -Filter *.jar).Count)" -ForegroundColor Green
