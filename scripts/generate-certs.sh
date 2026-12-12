
#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CERT_DIR="$ROOT_DIR/waf/certs"
BACKEND_CERT_DIR="$ROOT_DIR/be/certs"

umask 077

mkdir -p "$CERT_DIR"
mkdir -p "$BACKEND_CERT_DIR"

# Generate a certificate only if it is missing or expiring.
generate_certificate() {
    local cert_dir="$1"
    local name="$2"
    local san="$3"

    local cert="$cert_dir/$name.pem"
    local key="$cert_dir/$name-key.pem"

    if [[ -s "$cert" && -s "$key" ]] &&
       openssl x509 -checkend 86400 -noout \
           -in "$cert" >/dev/null 2>&1; then
        echo "[TLS] Existing $name certificate found."
        return 0
    fi

    echo "[TLS] Generating $name certificate..."

    openssl req -x509 -nodes -newkey rsa:2048 \
        -keyout "$key" \
        -out "$cert" \
        -days 365 \
        -subj "/CN=$name" \
        -addext "subjectAltName=$san" \
        -addext "extendedKeyUsage=serverAuth"

    chmod 600 "$key"
    chmod 644 "$cert"

    echo "[TLS] $name certificate generated successfully."
}

# Public-facing WAF certificate.
generate_certificate \
    "$CERT_DIR" \
    "localhost" \
    "DNS:localhost,IP:127.0.0.1"

# Internal Flask backend certificate.
generate_certificate \
    "$BACKEND_CERT_DIR" \
    "backend" \
    "DNS:backend,DNS:localhost,IP:127.0.0.1"

# Give Nginx the backend's public certificate for verification.
# Never copy the backend's private key into the WAF.
cp "$BACKEND_CERT_DIR/backend.pem" "$CERT_DIR/backend.pem"
chmod 644 "$CERT_DIR/backend.pem"

echo "[TLS] All certificates are ready."
