# Baixa uma cópia dos dados da SWAPI para src/main/resources/seed.
# Depois use swapi.source=seed para o sistema rodar sem depender da rede.
$ErrorActionPreference = "Stop"

$base = if ($env:SWAPI_BASE) { $env:SWAPI_BASE } else { "https://swapi.info/api" }
$dir = Join-Path $PSScriptRoot "..\src\main\resources\seed"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

foreach ($resource in "starships", "people", "planets") {
    $target = Join-Path $dir "$resource.json"
    Invoke-WebRequest -Uri "$base/$resource" -OutFile $target
    Write-Host "Salvo: $target"
}
