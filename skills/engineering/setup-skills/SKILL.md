---
name: setup-skills
description: Set up this repo once so engineering and workflow skills know where issues, domain notes, and decisions live—using tiny pointers in AGENTS.md so every turn stays fast and cache-friendly.
disable-model-invocation: true
argument-hint: "[optional: github | local | jira | linear]"
---

# setup-skills

**Why:** Agents forget everything between chats, so repo setup belongs in files—not repeated in chat. Because `AGENTS.md` is sent on every turn, we put only one-line pointers in `AGENTS.md` and keep the full instructions in `docs/agents/*.md` so skills open them only when needed.

*(Inspired by Matt Pocock's `setup-matt-pocock-skills`, adapted for a single `AGENTS.md` source of truth and lean context budgets.)*

## How to talk during setup

- Short sentences. Plain words. Talk like a teammate at a whiteboard.
- Put the recommended choice first so the user can say "yes" in one word.
- Ask **one question at a time**. Skip any question the repo already answered.

## Steps

### 1. Check the repo first (don't guess)

Read what is already there before asking anything:

- `git remote -v` — does this repo point to GitHub, GitLab, or nowhere yet?
- `AGENTS.md` and `CLAUDE.md` — does either exist? Does either already have `## Agent skills`?
- `docs/agents/` — was `/setup-skills` already run here?
- `.scratch/` — are local markdown specs/tickets already in use?
- `CONTEXT.md`, `CONTEXT-MAP.md`, and `docs/adr/` — do domain or decision docs exist?
- Monorepo signs — `pnpm-workspace.yaml`, `workspaces` in `package.json`, or multiple `packages/*/src` folders. If none exist, treat the repo as **single-context** without asking.
- Installed skills — check whether a `triage` skill is installed. If not, skip triage labels completely.

### 2. Share a 3-line summary, then ask only what's open

Start with a brief snapshot (what exists vs what you will set up), then resolve only the open choices, one message per choice:

#### Choice A: Where do issues and specs live?

Explain in one plain line: skills that write specs or tickets need to know whether to run `gh issue`, write markdown files in `.scratch/`, or use another tool.

Recommend based on what you found in step 1:
- **GitHub Issues (Recommended when remote is `github.com`)** — uses the `gh` CLI.
- **Local markdown (Recommended when solo or no remote)** — plain files in `.scratch/<feature>/`.
- **Custom tracker (Jira, Linear, GitLab, etc.)** — ask the user for 2–4 short lines on how they read, create, and close tickets (CLI command, MCP tool, or workflow), and write that straight into `docs/agents/issue-tracker.md`.

#### Choice B: Root instruction file (ask only when needed)

`AGENTS.md` is our default single source of truth across harnesses (Codex, Gemini / Antigravity, Pi, Hermes, Cursor):

- **Neither `AGENTS.md` nor `CLAUDE.md` exists:** propose creating `AGENTS.md`, plus a 1-line `CLAUDE.md` (`@AGENTS.md`) if they also run Claude Code.
- **`AGENTS.md` already exists:** update `AGENTS.md` in place (don't ask).
- **Only `CLAUDE.md` exists:** ask in one short question whether to keep `CLAUDE.md` as-is or create `AGENTS.md` as the main file with a pointer from `CLAUDE.md`.

#### Choice C: Triage labels (ask ONLY if `triage` skill is installed)

If `triage` is not installed, skip this completely. If it is installed, ask once:
> Keep the 5 default triage labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`)? **(Recommended: yes)**

Only ask for custom label names if they say no.

#### Choice D: Domain docs layout (ask ONLY if monorepo signs exist)

- **Normal repo:** use **single-context** (`CONTEXT.md` + `docs/adr/`) automatically without asking.
- **Monorepo:** ask once whether they want one root `CONTEXT.md` or per-package `CONTEXT.md` files listed in `CONTEXT-MAP.md`.

### 3. Show the draft before writing

Show the exact changes you plan to make and wait for a quick OK:

1. The tiny pointer block for `AGENTS.md` (keep it under 8 lines so it never bloats the prompt):
   ```markdown
   ## Agent skills

   - **Issue tracker:** [GitHub Issues via `gh` | Local files in `.scratch/` | Custom]. Rules: `docs/agents/issue-tracker.md`.
   - **Domain & ADRs:** [Single-context (`CONTEXT.md` + `docs/adr/`) | Multi-context (`CONTEXT-MAP.md`)]. Rules: `docs/agents/domain.md`.
   ```
   *(Add `- **Triage labels:** See docs/agents/triage-labels.md.` only if Choice C ran.)*
2. Which files will be written in `docs/agents/` (using the templates in this skill folder: [issue-tracker-github.md](./issue-tracker-github.md), [issue-tracker-local.md](./issue-tracker-local.md), [domain.md](./domain.md), and optional [triage-labels.md](./triage-labels.md)).

### 4. Write cleanly

- If `## Agent skills` already exists in `AGENTS.md` (or `CLAUDE.md`), replace only that section—never touch anything else in the file.
- Write `docs/agents/issue-tracker.md`, `docs/agents/domain.md`, and (only when `triage` is installed) `docs/agents/triage-labels.md`.
- End with two lines: what was written, and that they can edit `docs/agents/*.md` anytime by hand without re-running `/setup-skills`.

## Never

- Put full tracker commands or long templates directly inside `AGENTS.md` or `CLAUDE.md` (keep the front small and stable).
- Create empty `CONTEXT.md` or `docs/adr/` files up front—skills create those lazily when real terms or decisions exist.
- Overwrite user rules outside `## Agent skills`.
- Commit or push without the user's explicit OK.
