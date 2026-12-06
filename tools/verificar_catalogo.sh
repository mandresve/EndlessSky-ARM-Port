#!/bin/sh
# Descarga el catálogo oficial de PortMaster y busca si un juego ya está portado.
# Uso: ./verificar_catalogo.sh "endless sky" "hedgewars" "techmino"
set -e
TMP="${TMPDIR:-/tmp}/pm_ports.json"
curl -sL -o "$TMP" https://github.com/PortsMaster/PortMaster-New/releases/latest/download/ports.json
echo "Ports en catálogo: $(jq -r '.ports | length' "$TMP")"
for k in "$@"; do
  r=$(jq -r --arg k "$k" '.ports[] | select((.attr.title + " " + .name) | test($k; "i")) | .attr.title' "$TMP" | paste -sd'|' -)
  printf '%-25s %s\n' "$k" "${r:-NO ESTÁ}"
done
