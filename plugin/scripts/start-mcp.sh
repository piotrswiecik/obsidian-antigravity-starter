#!/bin/sh
set -eu

# Resolve script & plugin directories (follows symlinks if installed via --link)
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PLUGIN_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"

# Add common macOS/Linux Node locations for GUI-launched Antigravity sessions
for dir in \
  /opt/homebrew/bin \
  /usr/local/bin \
  "$HOME/.volta/bin" \
  "$HOME/.asdf/shims" \
  "$HOME/.local/share/mise/shims"
do
  if [ -d "$dir" ]; then
    PATH="$dir:$PATH"
  fi
done

if [ -d "$HOME/.nvm/versions/node" ]; then
  LATEST_NVM_BIN="$(ls -d "$HOME/.nvm/versions/node"/*/bin 2>/dev/null | sort -V | tail -n 1 || true)"
  if [ -n "$LATEST_NVM_BIN" ] && [ -d "$LATEST_NVM_BIN" ]; then
    PATH="$LATEST_NVM_BIN:$PATH"
  fi
fi
export PATH

# Resolve vault path: env override > .vault-path file > default $HOME/brain
if [ -n "${OBSIDIAN_VAULT_PATH:-}" ]; then
  VAULT_PATH="$OBSIDIAN_VAULT_PATH"
elif [ -f "$PLUGIN_DIR/.vault-path" ]; then
  VAULT_PATH="$(head -n 1 "$PLUGIN_DIR/.vault-path" | tr -d '\r\n')"
else
  VAULT_PATH="$HOME/brain"
fi

# Expand leading ~ if present
case "$VAULT_PATH" in
  "~") VAULT_PATH="$HOME" ;;
  "~/"*) VAULT_PATH="$HOME/${VAULT_PATH#~/}" ;;
esac

if [ ! -d "$VAULT_PATH" ]; then
  echo "obsidian-brain: vault directory does not exist: $VAULT_PATH" >&2
  exit 1
fi

if ! command -v npx >/dev/null 2>&1; then
  echo "obsidian-brain: 'npx' not found in PATH ($PATH). Please install Node.js." >&2
  exit 1
fi

exec node "$SCRIPT_DIR/mcp-no-roots.mjs" npx -y @modelcontextprotocol/server-filesystem "$VAULT_PATH"
