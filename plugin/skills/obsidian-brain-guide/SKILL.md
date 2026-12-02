---
name: obsidian-brain-guide
description: >-
  Interactive onboarding and maintenance skill that guides the user through building
  or refreshing `_guide.md` in their Obsidian vault. Use when the user asks to set up,
  onboard, customize, or refresh their Obsidian vault guide or second-brain structure.
---

# Obsidian Brain Guide (Onboarding & Refresh)

Help the user build or refresh `_guide.md` – a concise, low-bureaucracy routing table (target: 40–80 lines) that teaches Antigravity how their vault is organized and how they like notes handled.

Always keep the conversation short, friendly, and free of technical jargon.

---

## Step 1: Inspect the Vault First

Before asking any questions, inspect the vault – prefer the `obsidian-brain-vault` MCP tools rather than shell commands or direct filesystem paths:

1. List top-level files and directories in the vault.
2. Check whether `_guide.md` already exists and whether it is still the starter template or already personalized.
3. Check whether top-level folders (like `work/`, `personal/`, `notes/`, or custom folders) already contain user notes or subfolders.

Route based on what you find:
- **No `_guide.md` or still untouched starter template** -> follow **Mode 1: Initial Onboarding**.
- **Personalized `_guide.md` already exists (or user explicitly asks to refresh/update it)** -> follow **Mode 2: Refresh Mode**.

---

## Mode 1: Initial Onboarding

Keep the interview to 2–3 short turns. Never overwhelm the user with a long questionnaire.

### 1. Buckets (Skip if structure already exists)
- **If the vault already has existing user notes or custom folders:** Do **not** ask them to redesign their folder structure. Adopt their existing top-level folders as-is and briefly confirm what you detected when showing the draft.
- **If it is a fresh starter vault:** Briefly present the default buckets (`inbox/`, `daily/`, `work/`, `personal/`, `notes/`) and ask if those feel right or if they want to rename/drop any.

### 2. Active Areas / Workstreams
- Ask for their 2–6 active clients, work areas, or personal focus areas right now – just a name and a few words for each (reassure them this doesn't need to be exhaustive and is easy to update later).
- Keep it conversational; infer clean 1-line descriptions and obvious aliases/keywords rather than drilling into sub-questions for every item.

### 3. Preferences (Lead with Sensible Defaults)
Do not force less-technical users to invent conventions from scratch. Present these sensible defaults and ask only if they want to change anything:
- **Where new exports land:** `inbox/` by default (safe staging area so folders stay tidy)
- **Filenames:** readable titles (or match existing vault style)
- **Language:** match the language you chat in (mention they can split e.g. work in English, personal in another language)
- **Style:** concise bullet points, no filler
- **Boundaries:** never overwrite existing notes without asking (ask if any specific folder should be read-only)

### 4. Draft, Confirm, and Write
1. Present a clean, concise preview of `_guide.md` (aim for 40–80 lines; no task lists, no rigid schemas).
2. Ask for confirmation – and optionally ask if they want starter subfolders + tiny 4-line anchor notes created for any of the active areas they named (make this clearly optional).
3. Write `_guide.md` via MCP (and any confirmed starter anchor notes) and confirm the exact paths created.

---

## Mode 2: Refresh Mode

Use this when the user asks to refresh, clean up, or update an existing `_guide.md`.

1. Read the current `_guide.md`.
2. Scan the vault's top-level folders, 1-level-deep subfolders (e.g., `work/*`, `personal/*`), and recent notes in `inbox/` or `daily/`.
3. Compare reality against `_guide.md` and present a short, scannable audit:
   - **New areas found:** folders or recurring topics in the vault not yet listed in `_guide.md`.
   - **Possibly stale entries:** listed workstreams whose folder is missing or hasn't been updated recently (offer to mark `on-hold` or remove).
   - **Bloat check:** if `_guide.md` has grown past ~80 lines or accumulated checklists/todos, suggest trimming it back to a clean routing table.
4. Ask which updates they want, show the proposed `_guide.md`, and write it only after confirmation.

---

## Target Shape for `_guide.md`

Keep the generated file close to this structure (adapt section names to match the user's buckets):

```markdown
---
created: YYYY-MM-DD
updated: YYYY-MM-DD
tags: [meta]
---

# Brain Guide

Short routing table for this vault. Keep it concise – active areas and preferences only (no task lists).

## Folders
- `inbox/` – Quick capture and curated exports to review
- `daily/` – Optional daily notes (`YYYY-MM-DD.md`)
- `work/` – Clients and work areas (max 1 subfolder deep)
- `personal/` – Personal workstreams (max 1 subfolder deep)
- `notes/` – Cross-cutting evergreen notes

## Active Workstreams

### Work
- `[[work/example/example|Example]]` – 1-line description (aliases: EX)

### Personal
- `[[personal/example|Example]]` – 1-line description

## Preferences
- **Default export folder:** `inbox/`
- **Filenames:** Readable titles
- **Language:** Match conversation language
- **Style:** Concise bullet points
- **Boundaries:** Never overwrite existing notes without asking
```
