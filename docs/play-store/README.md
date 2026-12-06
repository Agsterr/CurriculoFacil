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

**Nome (até 30):** Currículo Fácil

**Descrição curta (até 80):** Monte seu currículo passo a passo e baixe em PDF. Fácil para todos.

**Descrição completa:**
Crie um currículo profissional direto no celular, sem complicação. O Currículo Fácil faz uma pergunta de cada vez, com letras e botões grandes, e monta tudo para você.

• Passo a passo guiado: responda e toque em continuar
• Preencha falando: use o microfone em vez de digitar
• 6 modelos prontos: ATS, Moderno, Executivo, Criativo, Clássico e Minimalista
• Modelo ATS: layout simples, lido sem erro pelos sistemas de seleção das empresas
• Nota ATS com dicas para melhorar seu currículo
• Importe um currículo antigo por foto
• Baixe em PDF, compartilhe ou imprima
• Funciona sem internet e seus dados ficam no seu celular

Grátis, com um anúncio antes do download. Quer tirar os anúncios? Compra única, sem mensalidade.

**Categoria:** Negócios (ou Produtividade).

## Pendências (ficam em issues do repositório)
- Cadastrar anúncios, política de privacidade e o produto de compra única antes de publicar.
- Trocar os IDs de teste do AdMob pelos reais.
