# Unity MCP Flatpak bridge

Fixes Unity MCP on Linux when Unity Hub is installed through Flatpak.

Unity creates its MCP Unix socket inside Flatpak's private `/tmp`, while Codex
runs on the host. The standard relay can start but cannot reach that socket,
eventually failing with:

```text
MCP startup failed: timed out awaiting tools/list after 30s
```

This wrapper discovers the active Unity Hub sandbox and runs Unity's own MCP
relay inside it, while preserving the stdio connection to Codex.

## One-command installation

Open the Unity project in the Editor, then run this command from the project's
root directory (the directory containing `Assets/` and `ProjectSettings/`):

```bash
curl -fsSL https://raw.githubusercontent.com/wanbnn/unity-mcp-flatpak/main/install.sh | bash
```

Restart Codex after installation.

To specify the project explicitly:

```bash
curl -fsSL https://raw.githubusercontent.com/wanbnn/unity-mcp-flatpak/main/install.sh \
  | bash -s -- --project /absolute/path/to/your/UnityProject
```

The installer:

1. installs `unity-mcp-flatpak` into `~/.local/bin`;
2. replaces the `unity_mcp` Codex MCP entry with the wrapper configuration;
3. leaves Unity packages and project files untouched.

## Requirements

- Linux
- Unity Hub installed as Flatpak (`com.unity.UnityHub`)
- Unity AI/MCP enabled in the project
- Codex CLI
- Bash, Python 3, Curl and Flatpak

The Unity project must be open while the MCP server is used.

## Installer options

```text
--project PATH       Unity project (default: current directory)
--name NAME          Codex MCP name (default: unity_mcp)
--install-dir PATH   Wrapper destination (default: ~/.local/bin)
--no-configure       Do not change Codex configuration
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/wanbnn/unity-mcp-flatpak/main/uninstall.sh | bash
```

Then restart Codex.

## How it works

The Unity MCP discovery file under `~/.unity/mcp/connections` contains a socket
such as `/tmp/unity-mcp-<project>-<pid>`. With Flatpak, that path is only valid
inside the Unity Hub sandbox. The wrapper:

- matches the discovery file to the configured Unity project;
- restores the user D-Bus environment often omitted from MCP child processes;
- finds the Flatpak instance containing the socket;
- enters that sandbox and launches Unity's bundled `relay_linux --mcp`;
- preserves stdin/stdout so the MCP JSON-RPC protocol reaches Codex unchanged.

## Security note

If you prefer to inspect scripts before running them:

```bash
git clone https://github.com/wanbnn/unity-mcp-flatpak.git
cd unity-mcp-flatpak
less install.sh unity-mcp-flatpak
./install.sh --project /path/to/your/UnityProject --source ./unity-mcp-flatpak
```

## License

MIT
