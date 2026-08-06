#!/usr/bin/env bash

set -euo pipefail

readonly REPOSITORY_RAW_URL="https://raw.githubusercontent.com/wanbnn/unity-mcp-flatpak/main"

project_path="${PWD}"
server_name="unity_mcp"
install_dir="${HOME}/.local/bin"
local_source=""
configure_codex=true

usage() {
    cat <<'EOF'
Install the Unity MCP Flatpak bridge.

Usage:
  install.sh [options]

Options:
  --project PATH       Unity project to connect (default: current directory)
  --name NAME          Codex MCP server name (default: unity_mcp)
  --install-dir PATH   Wrapper destination (default: ~/.local/bin)
  --no-configure       Install the wrapper without changing Codex configuration
  --source PATH        Install a local wrapper file (development/testing)
  -h, --help           Show this help
EOF
}

while (($#)); do
    case "$1" in
        --project)
            project_path="${2:?--project requires a path}"
            shift 2
            ;;
        --name)
            server_name="${2:?--name requires a value}"
            shift 2
            ;;
        --install-dir)
            install_dir="${2:?--install-dir requires a path}"
            shift 2
            ;;
        --no-configure)
            configure_codex=false
            shift
            ;;
        --source)
            local_source="${2:?--source requires a path}"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

for dependency in bash python3 flatpak; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        echo "Missing required command: $dependency" >&2
        exit 1
    fi
done

project_path="$(readlink -f -- "$project_path")"
if [[ ! -d "$project_path/Assets" || ! -d "$project_path/ProjectSettings" ]]; then
    echo "Not a Unity project: $project_path" >&2
    echo "Run this command from the Unity project directory or pass --project PATH." >&2
    exit 1
fi

mkdir -p "$install_dir"
install_path="$(readlink -m -- "$install_dir/unity-mcp-flatpak")"

temporary_file=""
cleanup() {
    if [[ -n "$temporary_file" && -f "$temporary_file" ]]; then
        rm -f -- "$temporary_file"
    fi
}
trap cleanup EXIT

if [[ -n "$local_source" ]]; then
    source_path="$(readlink -f -- "$local_source")"
else
    if ! command -v curl >/dev/null 2>&1; then
        echo "Missing required command: curl" >&2
        exit 1
    fi
    temporary_file="$(mktemp)"
    curl -fsSL "$REPOSITORY_RAW_URL/unity-mcp-flatpak" \
        --output "$temporary_file" </dev/null
    source_path="$temporary_file"
fi

bash -n "$source_path"
install -m 0755 "$source_path" "$install_path"

if [[ "$configure_codex" == true ]]; then
    if ! command -v codex >/dev/null 2>&1; then
        echo "Codex CLI was not found; wrapper installed but MCP was not configured." >&2
        echo "Install Codex, then rerun this installer." >&2
        exit 1
    fi

    if codex mcp get "$server_name" >/dev/null 2>&1; then
        codex mcp remove "$server_name" </dev/null
    fi
    codex mcp add "$server_name" -- \
        "$install_path" --project-path "$project_path" </dev/null
fi

cat <<EOF

Unity MCP Flatpak bridge installed successfully.

  Wrapper: $install_path
  Project: $project_path
  MCP name: $server_name

Keep the project open in Unity, then restart Codex.
EOF
