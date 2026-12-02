#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PLUGIN_NAME="obsidian-brain"
PLUGIN_SRC="$SCRIPT_DIR/plugin"
TEMPLATE_DIR="$SCRIPT_DIR/vault-template"
PLUGIN_DEST="$HOME/.gemini/config/plugins/$PLUGIN_NAME"

DEFAULT_VAULT="$HOME/brain"
VAULT_ARG=""
ASSUME_YES=0
LINK_PLUGIN=0
SKIP_GIT=0

usage() {
  cat <<'EOF'
Usage: ./setup.sh [vault-path] [options]

Sets up a local Obsidian vault and installs the obsidian-brain Antigravity plugin.

Arguments:
  vault-path    Path to your Obsidian vault (default: ~/brain)

Options:
  -y, --yes     Non-interactive mode (accept defaults without prompting)
  --link        Symlink the Antigravity plugin from this repo instead of copying
  --no-git      Skip running 'git init' in the vault
  -h, --help    Show this help message
EOF
}

expand_path() {
  local p="$1"
  case "$p" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s\n' "$HOME/${p#~/}" ;;
    /*) printf '%s\n' "$p" ;;
    *) printf '%s/%s\n' "$(pwd)" "$p" ;;
  esac
}

# Parse arguments
while [ $# -gt 0 ]; do
  case "$1" in
    -y|--yes)
      ASSUME_YES=1
      shift
      ;;
    --link)
      LINK_PLUGIN=1
      shift
      ;;
    --no-git)
      SKIP_GIT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [ -n "$VAULT_ARG" ]; then
        echo "Unexpected extra argument: $1" >&2
        usage >&2
        exit 1
      fi
      VAULT_ARG="$1"
      shift
      ;;
  esac
done

echo ""
echo "=== Obsidian + Antigravity Setup ==="
echo ""

# 1. Check prerequisites
if ! command -v npx >/dev/null 2>&1; then
  echo "Warning: 'npx' (Node.js) was not found in your PATH."
  echo "  The Antigravity filesystem MCP server requires Node.js to run."
  echo "  Install it from https://nodejs.org or via 'brew install node'."
  echo ""
fi

# 2. Determine vault path
if [ -n "$VAULT_ARG" ]; then
  RAW_VAULT="$VAULT_ARG"
elif [ "$ASSUME_YES" -eq 1 ]; then
  RAW_VAULT="$DEFAULT_VAULT"
else
  printf "Where should your Obsidian vault live? [~/brain]: "
  read -r RAW_VAULT
  if [ -z "$RAW_VAULT" ]; then
    RAW_VAULT="$DEFAULT_VAULT"
  fi
fi

VAULT_PATH="$(expand_path "$RAW_VAULT")"
# Strip trailing slash (except root)
VAULT_PATH="${VAULT_PATH%/}"

echo ""
echo "Vault path:   $VAULT_PATH"
echo "Plugin path:  $PLUGIN_DEST"
if [ "$LINK_PLUGIN" -eq 1 ]; then
  echo "Install mode: symlink (--link)"
else
  echo "Install mode: copy"
fi
echo ""

# 3. Warn if vault is inside iCloud Drive
case "$VAULT_PATH" in
  *"Mobile Documents"*)
    if [ "$SKIP_GIT" -eq 0 ]; then
      echo "Note: Vault path is inside iCloud Drive."
      echo "  Skipping 'git init' automatically because .git inside iCloud Drive can corrupt repos."
      echo ""
      SKIP_GIT=1
    fi
    ;;
esac

# 4. Create or preserve vault
VAULT_EXISTED=0
if [ -d "$VAULT_PATH" ] && [ -n "$(ls -A "$VAULT_PATH" 2>/dev/null || true)" ]; then
  VAULT_EXISTED=1
  echo "[1/3] Existing vault detected at $VAULT_PATH – keeping all existing files untouched."
else
  echo "[1/3] Creating starter vault at $VAULT_PATH..."
  mkdir -p "$VAULT_PATH"
  for folder in inbox daily work personal notes; do
    mkdir -p "$VAULT_PATH/$folder"
    if [ -f "$TEMPLATE_DIR/$folder/.gitkeep" ]; then
      cp "$TEMPLATE_DIR/$folder/.gitkeep" "$VAULT_PATH/$folder/.gitkeep"
    fi
  done

  if [ ! -f "$VAULT_PATH/.gitignore" ] && [ -f "$TEMPLATE_DIR/.gitignore" ]; then
    cp "$TEMPLATE_DIR/.gitignore" "$VAULT_PATH/.gitignore"
  fi

  if [ ! -f "$VAULT_PATH/_guide.md" ] && [ -f "$TEMPLATE_DIR/_guide.md" ]; then
    TODAY="$(date +%Y-%m-%d)"
    sed "s/^created: .*/created: $TODAY/" "$TEMPLATE_DIR/_guide.md" > "$VAULT_PATH/_guide.md"
  fi
fi

# 5. Initialize Git (if enabled and not already a repo)
if [ "$SKIP_GIT" -eq 1 ]; then
  echo "[2/3] Skipping Git initialization."
elif [ -d "$VAULT_PATH/.git" ]; then
  echo "[2/3] Git repository already initialized in $VAULT_PATH."
elif ! command -v git >/dev/null 2>&1; then
  echo "[2/3] 'git' not found – skipping Git initialization."
else
  echo "[2/3] Initializing Git repository in $VAULT_PATH..."
  git -C "$VAULT_PATH" init -q
fi

# 6. Install Antigravity plugin
echo "[3/3] Installing Antigravity plugin ($PLUGIN_NAME)..."
mkdir -p "$(dirname "$PLUGIN_DEST")"
chmod +x "$PLUGIN_SRC/scripts/start-mcp.sh"

if [ -L "$PLUGIN_DEST" ] || [ -d "$PLUGIN_DEST" ]; then
  rm -rf "$PLUGIN_DEST"
fi

if [ "$LINK_PLUGIN" -eq 1 ]; then
  ln -s "$PLUGIN_SRC" "$PLUGIN_DEST"
else
  cp -R "$PLUGIN_SRC" "$PLUGIN_DEST"
  chmod +x "$PLUGIN_DEST/scripts/start-mcp.sh"
fi

printf '%s\n' "$VAULT_PATH" > "$PLUGIN_DEST/.vault-path"

echo ""
echo "Done! Next steps:"
if [ "$VAULT_EXISTED" -eq 0 ]; then
  echo "  1. Open Obsidian -> 'Open folder as vault' -> select: $VAULT_PATH"
  echo "  2. In Antigravity, run: \"Help me set up my Obsidian vault guide\""
  if [ "$SKIP_GIT" -eq 0 ]; then
    echo "  3. (Optional) Connect a private Git remote for backup and laptop sync:"
    echo "     cd \"$VAULT_PATH\" && git add . && git commit -m \"Initial vault\" && git remote add origin <repo-url>"
  fi
else
  echo "  1. Your existing vault at $VAULT_PATH is connected to Antigravity."
  echo "  2. In Antigravity, run: \"Help me set up or refresh my Obsidian vault guide\""
fi
echo ""
