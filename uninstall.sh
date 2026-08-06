#!/usr/bin/env bash

set -euo pipefail

server_name="${1:-unity_mcp}"
install_path="${HOME}/.local/bin/unity-mcp-flatpak"

if command -v codex >/dev/null 2>&1 && codex mcp get "$server_name" >/dev/null 2>&1; then
    codex mcp remove "$server_name" </dev/null
fi

if [[ -f "$install_path" ]]; then
    rm -f -- "$install_path"
fi

echo "Unity MCP Flatpak bridge removed. Restart Codex to apply the change."
