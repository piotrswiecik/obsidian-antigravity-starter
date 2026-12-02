# Obsidian + Antigravity Starter

A lightweight, shareable setup that connects a local [Obsidian](https://obsidian.md) vault to [Antigravity](https://antigravity.google) so your AI assistant can:

1. **Pull context from your vault** before planning, writing, or coding (project notes, client context, recent daily logs).
2. **Export curated notes back to your vault** (plans, decisions, research summaries) with clean frontmatter and `[[wikilinks]]` – instead of dumping raw chat transcripts.

---

## Prerequisites

- **Obsidian** installed ([obsidian.md](https://obsidian.md))
- **Antigravity** installed
- **Node.js** (provides `npx` for the local filesystem MCP server – check with `node -v`, or install via [nodejs.org](https://nodejs.org) / `brew install node`)
- **Git** (optional, recommended for syncing and backing up your vault across machines)

---

## Quick Start

Run the setup script from this folder:

```bash
./setup.sh
```

By default it will:
1. Ask where you want your vault (default: `~/brain`).
2. Create a clean, low-bureaucracy starter vault (without overwriting anything if the folder already exists).
3. Initialize Git in the vault (unless skipped or inside iCloud Drive).
4. Install the `obsidian-brain` Antigravity plugin into `~/.gemini/config/plugins/obsidian-brain`.

### Useful flags

```bash
# Non-interactive setup at a custom path
./setup.sh ~/Documents/my-vault --yes

# Skip git init (e.g., if you use Obsidian Sync or iCloud)
./setup.sh ~/Documents/my-vault --no-git

# Developer mode: symlink the plugin from this repo instead of copying
./setup.sh ~/brain --link
```

### After running `./setup.sh`

1. Open **Obsidian** -> **Open folder as vault** -> select your vault folder (default `~/brain`).
2. Open **Antigravity** and run the guided onboarding prompt (takes ~2 minutes):
   - *"Help me set up my Obsidian vault guide"*
   Antigravity will inspect your vault, walk you through your active workstreams and defaults, and write `_guide.md` for you.
3. Day-to-day prompts to try:
   - *"Load Obsidian context for `<project>` before we start."*
   - *"Save a curated summary of our architecture decision to my Obsidian inbox."*
   - *"Refresh my Obsidian guide"* (run periodically to spot new folders or stale workstreams).

---

## Vault Structure (Flexible, Low-Bureaucracy)

```text
~/brain/
├── _guide.md    # Optional personal map of your active workstreams (Antigravity reads this first)
├── inbox/       # Quick capture + curated Antigravity exports awaiting review
├── daily/       # Optional daily notes (YYYY-MM-DD.md)
├── work/        # Clients and work areas (flat notes, or 1 subfolder per active client/area)
├── personal/    # Personal workstreams (flat notes, or 1 subfolder when a topic grows)
└── notes/       # Cross-cutting evergreen notes (tech, ideas, patterns) not tied to one client
```

**Guiding rule:** Max 1 folder level inside `work/` and `personal/`. When unsure where a note belongs, drop it in `notes/` or `inbox/` and connect it with `[[wikilinks]]`.

---

## Syncing Across Machines

- **Recommended (Git-first):** Keep your vault outside iCloud (e.g., `~/brain`) and push it to a private GitHub/GitLab repo. On a new laptop:
  1. `git clone <your-private-vault-repo> ~/brain`
  2. Clone this starter repo and run `./setup.sh ~/brain --yes`
  *(Existing notes are never overwritten.)*
- **Important iCloud warning:** Do **not** run `git init` inside an iCloud Drive folder. iCloud syncs `.git` internals out of order and can corrupt Git repositories. If you store your vault in iCloud Drive, use `--no-git` (the script also detects iCloud paths and warns you automatically).

---

## Updating or Uninstalling

- **Update the plugin:** Pull the latest version of this repo and re-run `./setup.sh <your-vault-path> --yes`.
- **Disable or uninstall:** Open the `obsidian-brain` plugin in Antigravity's Customizations page, or remove `~/.gemini/config/plugins/obsidian-brain`. Your vault notes are untouched.
