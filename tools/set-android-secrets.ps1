# Envia a chave de upload para os secrets do GitHub (Agsterr/CurriculoFacil), lendo android\key.properties
# e o .jks locais. Nada é mostrado na tela nem gravado em outro lugar.
# Uso: powershell -ExecutionPolicy Bypass -File tools\set-android-secrets.ps1
$ErrorActionPreference = 'Stop'
$repo  = 'Agsterr/CurriculoFacil'
$props = Join-Path (Split-Path -Parent $PSScriptRoot) 'android\key.properties'
$map = @{}
Get-Content $props | ForEach-Object { if ($_ -match '^\s*([^=#]+)=(.*)$') { $map[$Matches[1].Trim()] = $Matches[2].Trim() } }

function Put([string]$name, [string]$value) {
  $tmp = New-TemporaryFile
  try {
    [IO.File]::WriteAllText($tmp.FullName, $value, (New-Object Text.UTF8Encoding($false)))
    Get-Content -Raw $tmp.FullName | gh secret set $name -R $repo
  } finally { Remove-Item $tmp.FullName -Force }
}
Put 'ANDROID_KEY_ALIAS' $map['keyAlias']
Put 'ANDROID_KEYSTORE_PASSWORD' $map['storePassword']
Put 'ANDROID_KEY_PASSWORD' $map['keyPassword']
Put 'ANDROID_KEYSTORE_BASE64' ([Convert]::ToBase64String([IO.File]::ReadAllBytes($map['storeFile'])))
Write-Host 'Pronto: 4 secrets gravados em' $repo
