"""Gera lib/core/l10n/translations_{en,es}.dart a partir de tool/tr_data.py."""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from tr_data import T

def lit(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('\n', '\\n').replace('$', '\\$') + "'"

for idx, code, name in [(0, 'en', 'inglês'), (1, 'es', 'espanhol')]:
    lines = ["// GERADO por tool/gerar_traducoes.py a partir de tool/tr_data.py. Não edite à mão.",
             f"/// Traduções para {name}: chave = texto em português.",
             f"const Map<String, String> translations{code.capitalize()} = {{"]
    for k, v in T.items():
        lines.append(f"  {lit(k)}: {lit(v[idx])},")
    lines.append("};")
    open(os.path.join(os.path.dirname(__file__), '..', 'lib', 'core', 'l10n', f'translations_{code}.dart'), 'w').write("\n".join(lines) + "\n")
print(len(T), 'chaves')
