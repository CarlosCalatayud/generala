#!/usr/bin/env bash
# Crea, desde Linux/WSL, la solicitud y el .p12 del certificado «Apple Distribution».
# Los archivos se guardan en ~/generala-firma, FUERA del repositorio: no los subas a Git.
#
#   ci/certificado.sh solicitud tu@correo.com   → ~/generala-firma/solicitud.csr (súbela a Apple)
#   ci/certificado.sh p12 ~/Descargas/distribution.cer → ~/generala-firma/certificado.p12
#   ci/certificado.sh secretos ~/Descargas/perfil.mobileprovision → muestra los valores en base64
set -euo pipefail
DIR="$HOME/generala-firma"
mkdir -p "$DIR"
chmod 700 "$DIR"

case "${1:-}" in
  solicitud)
    email="${2:?Indica tu correo de Apple}"
    [ -f "$DIR/clave.key" ] || openssl genrsa -out "$DIR/clave.key" 2048
    chmod 600 "$DIR/clave.key"
    openssl req -new -key "$DIR/clave.key" -out "$DIR/solicitud.csr" \
      -subj "/emailAddress=$email/CN=Generala/C=ES"
    echo "Solicitud creada: $DIR/solicitud.csr"
    ;;
  p12)
    cer="${2:?Indica la ruta del .cer descargado de Apple}"
    openssl x509 -inform DER -in "$cer" -out "$DIR/certificado.pem"
    read -r -s -p "Contraseña para el .p12 (guárdala para el secreto P12_PASSWORD): " pass; echo
    # -legacy: el llavero de macOS no lee el cifrado por defecto de OpenSSL 3.
    openssl pkcs12 -export -legacy -inkey "$DIR/clave.key" -in "$DIR/certificado.pem" \
      -out "$DIR/certificado.p12" -passout "pass:$pass"
    echo "Creado: $DIR/certificado.p12"
    ;;
  secretos)
    profile="${2:?Indica la ruta del .mobileprovision}"
    echo "=== BUILD_CERTIFICATE_BASE64 ==="
    base64 -w0 "$DIR/certificado.p12"; echo
    echo "=== BUILD_PROVISION_PROFILE_BASE64 ==="
    base64 -w0 "$profile"; echo
    ;;
  *)
    sed -n '2,8p' "$0"
    exit 1
    ;;
esac
