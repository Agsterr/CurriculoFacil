"""Gera os ícones do Android a partir dos mestres 1024x1024 criados por
test/shots/play_store_test.dart (veja docs/play-store/README.md).

Uso: python3 tool/redimensionar_icones.py <pasta com icon_*_1024.png>
"""
import sys
from pathlib import Path
from PIL import Image

src = Path(sys.argv[1])
res = Path(__file__).resolve().parent.parent / "android/app/src/main/res"

legacy = Image.open(src / "icon_legacy_1024.png").convert("RGBA")
fg = Image.open(src / "icon_fg_1024.png").convert("RGBA")

# densidade: (ícone legado px, quadro adaptativo 108dp em px)
dens = {"mdpi": (48, 108), "hdpi": (72, 162), "xhdpi": (96, 216),
        "xxhdpi": (144, 324), "xxxhdpi": (192, 432)}
for name, (legacy_px, adaptive_px) in dens.items():
    d = res / f"mipmap-{name}"
    d.mkdir(parents=True, exist_ok=True)
    legacy.resize((legacy_px, legacy_px), Image.LANCZOS).save(d / "ic_launcher.png", optimize=True)
    fg.resize((adaptive_px, adaptive_px), Image.LANCZOS).save(d / "ic_launcher_foreground.png", optimize=True)

any_dir = res / "mipmap-anydpi-v26"
any_dir.mkdir(exist_ok=True)
(any_dir / "ic_launcher.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
    '    <background android:drawable="@drawable/ic_launcher_background"/>\n'
    '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>\n'
    '</adaptive-icon>\n')
(res / "drawable/ic_launcher_background.xml").write_text(
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">\n'
    '    <gradient android:angle="315" android:startColor="#FF1E3FFF" android:endColor="#FF6D28D9"/>\n'
    '</shape>\n')
print("ok")
