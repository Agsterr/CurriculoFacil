# Currículo Fácil

Aplicativo mobile profissional para **criar, editar e exportar currículos** direto do celular — com suporte offline, reconhecimento de texto e ditado por voz.

---

## O que faz

- Criação guiada de currículo (dados pessoais, experiência, formação, idiomas, habilidades)
- **6 estilos de currículo** (ATS, Moderno, Executivo, Criativo, Clássico, Minimalista) com miniaturas, cor e tamanho de texto ajustáveis
- **Modo passo a passo** (`/guide`): uma pergunta por tela, letras e botões grandes, microfone, avanço automático nas escolhas e resumo escrito pelo app; feito para qualquer pessoa, inclusive idosos
- **Análise ATS**: nota de 0 a 100 e dicas para o currículo passar por robôs/IA de seleção
- Pré-visualização em tempo real com personalização de estilo
- Exportação em **PDF** para compartilhar ou imprimir
- **OCR** — importar dados de um currículo existente via foto
- **Ditado por voz** — preencher campos falando
- Foto de perfil com recorte
- Múltiplos currículos salvos localmente
- Funciona **offline** (SQLite)

---

## Anúncios (monetização)

O app é grátis e **criar o currículo não exige anúncio**. Ao tocar em *Baixar PDF* ou *Imprimir*, um
anúncio **intersticial** (tela cheia, o que mais paga) abre na hora, sem pergunta, e o PDF sai ao fechá-lo.
Se não houver anúncio disponível, o PDF é entregue mesmo assim.

- **Remover anúncios:** compra única (produto `remove_ads` no Play Console, preço R$ 40,00 definido lá). Código em `lib/core/services/premium/`. Quem reinstala recupera a compra sozinho.
- Código: `lib/core/services/ads/` (`AdService`, `runWithAd`).
- Configure `ADMOB_INTERSTITIAL_ID` no `.env` e o ID do app em `android/app/src/main/AndroidManifest.xml`
  (hoje são os **IDs de teste** do Google: não rendem dinheiro). Em debug sempre usa teste.

---

## Idiomas

O app fala **português, inglês e espanhol**. Segue o idioma do celular; o botão de globo (tela inicial e passo a passo) deixa escolher outro.
O PDF tem o próprio idioma (Personalizar → *Idioma do currículo*), começando pelo idioma do app na criação.

- O texto-fonte é o português: `context.tr('texto em português', {'arg': valor})`. Sem tradução, cai no português.
- Traduções em `tool/tr_data.py`; depois rode `python3 tool/gerar_traducoes.py` (gera `lib/core/l10n/translations_*.dart`).
- `test/core/l10n_test.dart` falha se uma chave usada no código não tiver tradução.
- Capturas em inglês/espanhol: `SHOTS_DIR=<pasta> flutter test test/shots/idiomas_test.dart`.

## Tecnologias

| Camada | Stack |
|--------|-------|
| Framework | Flutter 3 (Dart) |
| Estado | Riverpod |
| Navegação | go_router |
| Banco local | SQLite (sqflite) |
| PDF | pdf, printing |
| OCR | Google ML Kit |
| Voz | speech_to_text |
| Monetização | Google Mobile Ads, in-app purchase |

---

## Como rodar

### Pré-requisitos

- Flutter SDK 3.2+
- Android Studio ou VS Code com extensão Flutter

### Passos

```bash
git clone https://github.com/Agsterr/CurriculoFacil.git
cd CurriculoFacil
flutter pub get
flutter run
```

Crie um arquivo `.env` na raiz se necessário (veja dependência `flutter_dotenv` no `pubspec.yaml`).

---

## Build para release

```bash
# Android
flutter build apk --release

# Ou App Bundle para Play Store
flutter build appbundle --release
```

---

## Estrutura

```text
lib/
├── core/services/pdf/   # Motor de PDF: kit comum + um arquivo por estilo (templates/)
├── core/services/ads/   # Anúncio antes do download
├── features/resume/     # Telas e lógica do currículo (inclui ATS em domain/services)
├── models/              # Modelos de dados
├── services/            # Serviços de persistência
├── repositories/        # Repositórios
└── shared/widgets/      # Componentes reutilizáveis
```

---

## Autor

**Agster Junior da Costa Santos** — [GitHub](https://github.com/Agsterr)

---

## Conferir as telas

```bash
SHOTS_DIR=/tmp/shots flutter test test/shots   # telas e PDFs de exemplo em PNG/PDF
```
