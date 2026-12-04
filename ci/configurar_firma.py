#!/usr/bin/env python3
"""Prepara la configuración Release del objetivo de app para firmar con un perfil App Store.

Solo modifica el bloque Release del objetivo «Generala» (el que tiene PRODUCT_BUNDLE_IDENTIFIER),
para no aplicar el perfil al paquete GeneralaKit. Se ejecuta en CI; no hace falta subir el cambio.

Uso: configurar_firma.py project.pbxproj --team T --bundle B --profile UUID --build N
"""
import argparse
import re
import sys

parser = argparse.ArgumentParser()
parser.add_argument("pbxproj")
parser.add_argument("--team", required=True)
parser.add_argument("--bundle", required=True)
parser.add_argument("--profile", required=True, help="UUID del perfil de aprovisionamiento")
parser.add_argument("--build", required=True, help="Número de compilación (CFBundleVersion)")
args = parser.parse_args()

text = open(args.pbxproj, encoding="utf-8").read()
blocks = list(re.finditer(r"/\* Release \*/ = \{\n\t\t\tisa = XCBuildConfiguration;.*?\n\t\t\};", text, re.S))
targets = [m for m in blocks if "PRODUCT_BUNDLE_IDENTIFIER" in m.group(0)]
if len(targets) != 1:
    sys.exit(f"Se esperaba un bloque Release del objetivo de app y hay {len(targets)}")

block = targets[0].group(0)
replacements = {
    r"CODE_SIGN_STYLE = \w+;": "CODE_SIGN_STYLE = Manual;",
    r"CURRENT_PROJECT_VERSION = [^;]+;": f"CURRENT_PROJECT_VERSION = {args.build};",
    r"PRODUCT_BUNDLE_IDENTIFIER = [^;]+;": f"PRODUCT_BUNDLE_IDENTIFIER = {args.bundle};",
}
for pattern, value in replacements.items():
    block, count = re.subn(pattern, value, block)
    if count != 1:
        sys.exit(f"No se encontró {pattern}")

extra = (
    f'\t\t\t\tCODE_SIGN_IDENTITY = "Apple Distribution";\n'
    f"\t\t\t\tDEVELOPMENT_TEAM = {args.team};\n"
    f'\t\t\t\tPROVISIONING_PROFILE_SPECIFIER = "{args.profile}";\n'
)
block = block.replace("buildSettings = {\n", "buildSettings = {\n" + extra, 1)
text = text[: targets[0].start()] + block + text[targets[0].end():]
open(args.pbxproj, "w", encoding="utf-8").write(text)
print(f"Firma configurada: equipo {args.team}, {args.bundle}, perfil {args.profile}, compilación {args.build}")
