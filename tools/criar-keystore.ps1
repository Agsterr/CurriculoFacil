# Cria a chave de upload do Currículo Fácil e o android/key.properties.
# A senha é digitada só aqui (não aparece na tela nem vai para o chat/repositório).
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$jks  = Join-Path $env:USERPROFILE '.android\curriculofacil-upload.jks'
$props = Join-Path $repo 'android\key.properties'

if (Test-Path $jks) { throw "Já existe $jks. Não vou sobrescrever." }

$s1 = Read-Host 'Crie uma senha para a chave (mín. 6 caracteres)' -AsSecureString
$s2 = Read-Host 'Repita a senha' -AsSecureString
$p1 = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s1))
$p2 = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s2))
if ($p1 -ne $p2 -or $p1.Length -lt 6) { throw 'Senhas diferentes ou curtas demais.' }

& keytool -genkeypair -v -keystore $jks -alias upload -keyalg RSA -keysize 2048 -validity 10000 `
  -storepass $p1 -keypass $p1 -dname 'CN=Curriculo Facil, O=FocoDev Sistemas, C=BR'
if ($LASTEXITCODE -ne 0) { throw 'keytool falhou.' }

$jksFwd = $jks -replace '\\','/'
@"
storePassword=$p1
keyPassword=$p1
keyAlias=upload
storeFile=$jksFwd
"@ | Set-Content -Path $props -Encoding ascii

Write-Host "`nPronto."
Write-Host "Chave:  $jks"
Write-Host "Config: $props (ignorado pelo git)"
Write-Host 'GUARDE a senha e uma cópia do .jks em um gerenciador de senhas: se perder, o Google precisa resetar a chave.'
