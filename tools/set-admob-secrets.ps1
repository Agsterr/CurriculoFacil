# Grava os IDs reais do AdMob como secrets do GitHub (Agsterr/CurriculoFacil).
# IDs: ID do app (ca-app-pub-XXXX~YYYY) e dos blocos de anuncio (ca-app-pub-XXXX/ZZZZ).
# Uso: powershell -ExecutionPolicy Bypass -File tools\set-admob-secrets.ps1
$ErrorActionPreference = 'Stop'
$repo = 'Agsterr/CurriculoFacil'

function Set-Id($nome, $pergunta, $padrao) {
  $v = (Read-Host $pergunta).Trim()
  if ($v -notmatch $padrao) { throw "Formato invalido para $nome (esperado $padrao)." }
  $v | gh secret set $nome -R $repo
  if ($LASTEXITCODE -ne 0) { throw 'gh falhou (rode gh auth status).' }
  Write-Host "OK: $nome gravado."
}

Set-Id 'ADMOB_APP_ID'       'ID do app AdMob (ca-app-pub-...~...)'          '^ca-app-pub-\d+~\d+$'
Set-Id 'ADMOB_BANNER'       'ID do bloco Banner (ca-app-pub-.../...)'        '^ca-app-pub-\d+/\d+$'
Set-Id 'ADMOB_INTERSTITIAL' 'ID do bloco Intersticial (ca-app-pub-.../...)'  '^ca-app-pub-\d+/\d+$'

Write-Host "Pronto. O proximo push na main publica o app com os anuncios reais."
