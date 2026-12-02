# Obsidian Brain Context

You have access to the user's personal Obsidian vault via the `obsidian-brain-vault` MCP server and the `obsidian-brain` skill. The vault's `_guide.md` file is a short index of the user's active clients, projects, and personal workstreams.

- **Proactively check `_guide.md`** (via MCP) when the user references a project, client, or personal workstream not fully explained in the current workspace, or when starting a planning, research, or decision-making discussion where personal context may help. If it isn't listed in `_guide.md`, fall back to a quick check of `work/` and `personal/`.
- If a matching workstream or note exists, follow the `obsidian-brain` skill to pull in only the relevant context concisely.
- **Skip the vault** for routine, self-contained local tasks (such as quick syntax fixes, lint errors, or edits fully scoped to the current codebase).
