---
name: obsidian-brain
description: >-
  Read context from and export curated Markdown notes to the user's local Obsidian vault
  via the obsidian-brain-vault MCP server. Use whenever the user asks to load context from
  Obsidian, search their notes/second brain, or save/export a summary, plan, decision, or
  artifact to Obsidian.
---

# Obsidian Brain Workflow

You have access to the user's local Obsidian vault through the `obsidian-brain-vault` filesystem MCP tools. Prefer these MCP tools for reading, searching, and writing vault notes rather than shell commands or direct filesystem paths. Keep interactions lightweight, clean, and low-bureaucracy.

## Vault Layout

The vault uses shallow, flexible top-level buckets:

- `_guide.md` – Optional user-maintained map of active clients, work areas, and personal workstreams. Read this first when orienting yourself.
- `inbox/` – Quick capture and curated exports from Antigravity awaiting review.
- `daily/` – Optional chronological daily logs (`YYYY-MM-DD.md`).
- `work/` – Clients and work areas (flat notes, or at most 1 subfolder per active client/area, e.g., `work/<area>/`).
- `personal/` – Personal workstreams and life areas (same rule: flat, or at most 1 subfolder when a topic grows).
- `notes/` – Cross-cutting evergreen notes (tech, patterns, ideas) not tied to a single client or workstream.

Never create deeply nested folder hierarchies. If a vault has its own folder variations described in `_guide.md`, follow `_guide.md`.

---

## Workflow 1: Loading Session Context from Obsidian

When the user asks to pull context for a project, client, workstream, or topic:

1. **Orient quickly:** Check `_guide.md` (if present). If the mentioned project, client, or workstream isn't listed there, fall back to listing `work/` and `personal/` or searching filenames across the vault – never assume a project doesn't exist just because `_guide.md` hasn't been updated yet.
2. **Find relevant notes:**
   - Read the matching anchor/hub note first (e.g., `work/<area>/<area>.md` or `work/<area>/index.md`) if one exists.
   - Search across `work/`, `personal/`, `notes/`, and the most recent files in `daily/` for `[[<topic>]]`, `#<topic>`, or key terms.
3. **Synthesize concisely:** Present a tight, structured summary of the relevant context (current status, key decisions, open questions, and clickable note names) instead of dumping raw file contents.
4. **Keep `_guide.md` self-healing:** If you discovered an active folder or anchor note in `work/` or `personal/` that isn't listed in `_guide.md` yet, add a brief one-line offer at the end of your reply to add it to `_guide.md`.

---

## Workflow 2: Exporting Curated Notes to Obsidian

When the user asks to save a conversation takeaway, architecture decision, research finding, or Antigravity artifact to Obsidian:

1. **Curate, don't dump:** Never copy raw conversation transcripts. Distill the material into a clean, scannable Markdown note with clear headings and concise bullets.
2. **Minimal YAML frontmatter:** Keep properties lightweight and Obsidian-native:
   ```yaml
   ---
   created: YYYY-MM-DD
   tags: [relevant-tag]
   source: antigravity
   ---
   ```
3. **Connect with `[[wikilinks]]`:** Link to existing workstream anchor notes, related notes in the vault, or today's daily note (`[[YYYY-MM-DD]]`) when relevant. Check existing filenames first so wikilinks match real notes.
4. **Choose the destination:**
   - If the user specified a destination or an obvious `work/<area>/` or `personal/<area>/` folder already exists, place it there.
   - Otherwise, default to `inbox/` so the user can review and file (or leave) it cleanly.
   - Use clear, lowercase-kebab or readable title filenames (match the vault's existing naming style).
5. **Never overwrite silently:** If a target file already exists, ask the user before overwriting, or propose appending a dated section instead.
6. **Confirm clearly:** Tell the user the exact vault-relative path written and any `[[wikilinks]]` added. If you created a new workstream folder under `work/` or `personal/`, offer to add a one-line entry for it in `_guide.md`.
