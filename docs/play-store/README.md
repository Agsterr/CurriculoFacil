# Imagens e textos da Play Store

| Arquivo | Onde usar na Play Console | Tamanho |
|---|---|---|
| `icone-512.png` | Ícone do app | 512 × 512 |
| `grafico-recursos-1024x500.png` | Gráfico de recursos | 1024 × 500 |
| `telefone-1…6-*.png` | Capturas de tela do telefone (mínimo 2, máximo 8) | 1080 × 1920 |
| `icone-1024.png` | Mestre do ícone (arquivo de trabalho) | 1024 × 1024 |

O ícone do aplicativo no Android (legado e adaptativo, Android 8+) já está em
`android/app/src/main/res/` (`mipmap-*`, `mipmap-anydpi-v26`, `drawable/ic_launcher_background.xml`).

## Refazer as imagens (mudou uma tela?)

```bash
export SHOTS_DIR=/tmp/curriculo_shots PLAY_DIR=$PWD/docs/play-store
# 1) PDFs de exemplo e imagens deles
TEMPLATES=ats,modern,executive,creative flutter test test/shots/pdfs_test.dart
for t in ats modern executive creative; do pdftoppm -r 110 -png -singlefile $SHOTS_DIR/pdf_$t.pdf $SHOTS_DIR/p_$t-1; done
# 2) ícone, gráfico e capturas
flutter test test/shots/play_store_test.dart
# 3) ícones do Android
python3 tool/redimensionar_icones.py $SHOTS_DIR
```

As capturas usam telas reais do app com dados de exemplo (nome fictício).
Olhe os PNGs antes de enviar para a loja.

## Textos sugeridos (pt-BR)

**Nome (até 30):** Currículo Fácil: Modelos PDF

**Descrição curta (até 80):** Currículo grátis em PDF: modelos prontos, passo a passo e nota ATS

**Descrição completa:**
Faça seu currículo grátis em minutos e baixe em PDF, direto no celular. O Currículo Fácil faz uma pergunta de cada vez, com letras e botões grandes, e monta tudo para você.

Ideal para quem busca o primeiro emprego, quer mudar de área ou não tem computador.

• Passo a passo guiado: responda e toque em continuar
• Preencha falando: use o microfone em vez de digitar
• 6 modelos de currículo prontos: ATS, Moderno, Executivo, Criativo, Clássico e Minimalista
• Modelo ATS: layout simples, lido sem erro pelos sistemas de seleção das empresas
• Nota ATS com dicas para melhorar seu currículo
• Formato internacional: sem foto e só com a cidade, como pedem vagas nos EUA, Canadá e Europa
• Currículo em português, inglês e espanhol
• Importe um currículo antigo por foto
• Baixe em PDF, compartilhe ou imprima
• Funciona sem internet e seus dados ficam no seu celular

Grátis, com um anúncio antes do download. Quer tirar os anúncios? Compra única, sem mensalidade.

**Categoria:** Negócios (ou Produtividade).

## Pendências (ficam em issues do repositório)
- Cadastrar anúncios, política de privacidade e o produto de compra única antes de publicar.
- Trocar os IDs de teste do AdMob pelos reais.

## Textos da ficha em inglês (en-US)

**Nome (até 30):** Currículo Fácil: Resume Maker

**Descrição curta (até 80):** Free resume maker: ready templates, step by step guide and ATS score, in PDF

**Descrição completa:**
Make a free professional resume in minutes and download it as a PDF, right on your phone. Currículo Fácil asks one question at a time, with big letters and buttons, and builds everything for you.

• Guided step by step: answer and tap continue
• Fill it in by voice: use the microphone instead of typing
• 6 ready-made styles: ATS, Modern, Executive, Creative, Classic and Minimalist
• ATS style: a simple layout that company screening systems read without errors
• ATS score with tips to improve your resume
• International format: no photo and city only, as US, Canada and UK employers expect
• Resume in English, Portuguese and Spanish
• Import an old resume from a photo
• Download as PDF, share or print
• Works offline and your data stays on your phone

Free, with one ad before the download. Want to remove the ads? One-time purchase, no subscription.

## Textos da ficha em espanhol (es-419)

**Nombre (hasta 30):** Currículo Fácil: Crear CV

**Descripción corta (hasta 80):** Currículum gratis en PDF: modelos listos, paso a paso y nota ATS

**Descripción completa:**
Crea tu currículum profesional gratis en minutos y descárgalo en PDF, directo en tu celular. Currículo Fácil hace una pregunta a la vez, con letras y botones grandes, y arma todo por ti.

• Paso a paso guiado: responde y toca continuar
• Rellena hablando: usa el micrófono en lugar de escribir
• 6 modelos listos: ATS, Moderno, Ejecutivo, Creativo, Clásico y Minimalista
• Modelo ATS: diseño simple, leído sin errores por los sistemas de selección de las empresas
• Nota ATS con consejos para mejorar tu currículum
• Formato internacional: sin foto y solo con la ciudad, como piden las empresas de EE. UU., Canadá y Europa
• Currículum en español, inglés y portugués
• Importa un currículum antiguo desde una foto
• Descarga en PDF, comparte o imprime
• Funciona sin internet y tus datos se quedan en tu celular

Gratis, con un anuncio antes de la descarga. ¿Quieres quitar los anuncios? Compra única, sin suscripción.

Las capturas en inglés y español están en `en/` y `es/` (gerar com o workflow "Imagens da Play (en/es)").
