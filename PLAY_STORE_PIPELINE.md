# Publicação automática na Google Play

O workflow **Play Store** (`.github/workflows/play-release.yml`) roda a cada push na `main` que mexe em
`lib/`, `assets/`, `android/` ou `pubspec.yaml`: builda o `.aab` assinado e envia para o **teste fechado (alpha)**.
Sem a conta de serviço, o `.aab` fica nos *Artifacts* da execução. Faixa: variável `PLAY_TRACK`
(`internal`, `alpha`, `beta`, `production`) ou o input da execução manual.

## Uma vez só
1. **Chave de upload**: `powershell -ExecutionPolicy Bypass -File tools\criar-keystore.ps1`.
2. **Secrets da chave**: `powershell -ExecutionPolicy Bypass -File tools\set-android-secrets.ps1`
   (grava `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).
3. **Primeiro `.aab` manual**: *Actions → Play Store → Run workflow*, baixe o `.aab` em *Artifacts* e envie em
   *Testar e lançar → Teste fechado* no Play Console (aceite o Assinatura de apps do Google Play).
4. **Conta de serviço** (Google Cloud, mesma conta da Play): ative a *Google Play Android Developer API*, crie a conta
   de serviço, gere a chave JSON, convide o e-mail dela em *Usuários e permissões* do Play Console com permissão de
   lançar em faixas de teste, e grave: `gh secret set PLAY_SERVICE_ACCOUNT_JSON -R Agsterr/CurriculoFacil < chave.json`
   (apague o `chave.json` depois).
5. Enquanto o app não for aprovado, o envio fica como rascunho. Depois da 1ª aprovação, crie a variável
   `PLAY_RELEASE_STATUS=completed`.

## Versão
`versionName` vem do `version:` do `pubspec.yaml`; `versionCode` = `1000 + número da execução`.
