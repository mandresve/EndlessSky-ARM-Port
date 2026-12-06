#!/bin/sh
# Downloads PortMaster's official catalogue and reports whether a game is already ported.
# Usage: ./tools/check_catalog.sh "endless sky" "hedgewars"
set -e
TMP="${TMPDIR:-/tmp}/pm_ports.json"
curl -sL -o "$TMP" https://github.com/PortsMaster/PortMaster-New/releases/latest/download/ports.json
echo "Ports in the catalogue: $(jq -r '.ports | length' "$TMP")"
for k in "$@"; do
  r=$(jq -r --arg k "$k" '.ports[] | select((.attr.title + " " + .name) | test($k; "i")) | .attr.title' "$TMP" | paste -sd'|' -)
  printf '%-25s %s\n' "$k" "${r:-NOT PORTED}"
done
