#!/bin/bash
# Carinae Dossiê — LIGA O REPOSITÓRIO PÚBLICO DO DOSSIÊ neste computador (Debian 13 / Ubuntu e derivados, amd64)
# Depois disto o Carinae Dossiê aparece na loja Órbita (e em qualquer loja do Debian), instala-se com
# um clique e recebe as versões novas sozinho. É independente da Carinae Planilha.
#
#   curl -fsSL https://leothemurphy.github.io/carinae-dossie/ligar.sh | sudo bash                  ligar
#   curl -fsSL https://leothemurphy.github.io/carinae-dossie/ligar.sh | sudo bash -s -- --voltar   desligar (não desinstala o Dossiê)
set -euo pipefail
URL="https://leothemurphy.github.io/carinae-dossie"
FPR=50822BA491843ACAB47F8195C66F68A3D474FFE1
LISTA=/etc/apt/sources.list.d/carinaeos-dossie.list
CHAVE=/usr/share/keyrings/carinaeos-dossie.gpg
[ "$(id -u)" = 0 ] || { echo "Corra com sudo."; exit 1; }

if [ "${1:-}" = "--voltar" ]; then
    rm -f "$LISTA" "$CHAVE"
    apt-get -q update >/dev/null 2>&1 || true
    echo "Desligado: o repositório do Carinae Dossiê."
    exit 0
fi

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
curl -fsSL "$URL/carinaeos-dossie.gpg" -o "$T/chave.gpg"
[ "$(gpg --show-keys --with-colons "$T/chave.gpg" 2>/dev/null | awk -F: '/^fpr/{print $10; exit}')" = "$FPR" ] \
    || { echo "PAREI: a chave descarregada não é a do Carinae Dossiê."; exit 1; }
install -D -m 644 "$T/chave.gpg" "$CHAVE"
echo "# Carinae Dossiê — repositório do CarinaeOS ($URL)
deb [signed-by=$CHAVE] $URL estavel main" > "$LISTA"
apt-get -q update -o Dir::Etc::sourcelist="$LISTA" -o Dir::Etc::sourceparts=- -o APT::Get::List-Cleanup=0 >/dev/null
command -v appstreamcli >/dev/null && appstreamcli refresh --source=os --force >/dev/null 2>&1 || true
echo "Ligado. O Carinae Dossiê está na loja Órbita (ou: sudo apt install carinae-dossie)."
