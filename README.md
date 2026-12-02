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

### Automatic Sync with Git (Optional)

If you use the Git-first setup and want hands-off background syncing across machines (including notes Antigravity writes via MCP), follow these steps once on your primary Mac using Obsidian's [Git](https://community.obsidian.md/plugins/obsidian-git) community plugin.

#### 1. Configure GitHub auth (non-interactive for Obsidian)

Because Obsidian is a GUI app, Git must push and pull without prompting for a password or SSH passphrase. The easiest setup on macOS is the GitHub CLI (`gh`):

```bash
# Install gh if you don't have it yet
brew install gh

# Log in (choose: GitHub.com -> HTTPS -> Login with a web browser)
gh auth login

# Configure Git to use gh for non-interactive credentials
gh auth setup-git
```

*(Prefer SSH? Add your key to macOS Keychain with `ssh-add --apple-use-keychain ~/.ssh/id_ed25519` and set `UseKeychain yes` in `~/.ssh/config`.)*

#### 2. Create a private repo and push your vault

```bash
cd ~/brain
git add .
git commit -m "Initial vault"

# Creates a private repo named "brain" on your GitHub account and pushes it
gh repo create brain --private --source=. --remote=origin --push
```

*(Alternatively, create an empty private repo on GitHub manually and run `git remote add origin <repo-url> && git push -u origin main`.)*

#### 3. Install and configure the Git plugin in Obsidian

1. Open your vault in Obsidian and go to **Settings -> Community plugins**.
2. If Restricted Mode is on, click **Turn on community plugins**.
3. Click **Browse**, search for **Git** (note: search for `Git`, not `obsidian-git` – see the [plugin page](https://community.obsidian.md/plugins/obsidian-git)), click **Install**, then **Enable**.
4. Open **Settings -> Git** and configure:
   - **Pull on startup:** ON *(prevents most merge conflicts when switching machines)*
   - **Auto commit-and-sync interval (minutes):** `10` *(or enable **Auto commit-and-sync after stopping file edits** at `5` minutes)*
   - **Pull on commit-and-sync** & **Push on commit-and-sync:** leave ON *(default)*
   - **Commit message:** `vault backup: {{date}}` *(default is fine)*

#### 4. Smoke-test syncing

1. Edit any note (or `_guide.md`).
2. Press `Cmd+P` (Command Palette) and run **Git: Commit-and-sync**.
3. Confirm the notification says push succeeded with no errors, and check your private GitHub repo to see the commit.

#### 5. Spin up a second machine (e.g., laptop)

1. Authenticate `gh` (`gh auth login && gh auth setup-git`).
2. Clone your private vault:
   ```bash
   gh repo clone <your-github-username>/brain ~/brain
   ```
3. Clone this starter repo and run:
   ```bash
   ./setup.sh ~/brain --yes
   ```
   *(Existing notes are never overwritten.)*
4. Open `~/brain` in Obsidian and turn on Community Plugins – your plugin list and Git plugin settings come along with the repo, while noisy `.obsidian/workspace*.json` and `.obsidian/cache` files stay ignored by `.gitignore`.

---

## Using with Claude Code or Other Agent Harnesses

Almost everything in this setup is harness-agnostic – only the plugin registration wrapper (`plugin.json` / `mcp_config.json` in `~/.gemini/config/plugins/`) is specific to Antigravity:

- **Vault (`~/brain`, `_guide.md`, notes):** 100% plain Markdown + Git; works with any tool.
- **Skills (`plugin/skills/*/SKILL.md`):** Follow the standard Agent Skills format (YAML `name`/`description` + Markdown). To use them in Claude Code, symlink each skill folder into `~/.claude/skills/`:
  ```bash
  ln -sfn ~/.gemini/config/plugins/obsidian-brain/skills/obsidian-brain ~/.claude/skills/obsidian-brain
  ln -sfn ~/.gemini/config/plugins/obsidian-brain/skills/obsidian-brain-guide ~/.claude/skills/obsidian-brain-guide
  ```
- **MCP server (`plugin/scripts/start-mcp.sh`):** Runs the standard `@modelcontextprotocol/server-filesystem` over stdio. Register it in Claude Code via `claude mcp add obsidian-brain-vault -- ~/.gemini/config/plugins/obsidian-brain/scripts/start-mcp.sh` (or in `~/.claude.json` / `.mcp.json`).
- **Proactive rule (`plugin/rules/AGENTS.md`):** Plain Markdown – reference or include its contents in `~/.claude/CLAUDE.md`.

---

## Updating or Uninstalling

- **Update the plugin:** Pull the latest version of this repo and re-run `./setup.sh <your-vault-path> --yes`.
- **Disable or uninstall:** Open the `obsidian-brain` plugin in Antigravity's Customizations page, or remove `~/.gemini/config/plugins/obsidian-brain`. Your vault notes are untouched.
