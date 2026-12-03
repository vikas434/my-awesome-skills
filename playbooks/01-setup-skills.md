# Playbook 01: Wire Up Any Repo Once with `/setup-skills`

**In short:** Run `/setup-skills` once in a repo so every other skill knows where your tickets, specs, and architecture notes live. Instead of stuffing long rules into `AGENTS.md`, it adds 2–3 one-line pointers at the top and tucks the full instructions into `docs/agents/*.md`.

*(Inspired by Matt Pocock's `setup-matt-pocock-skills`, reshaped around a single `AGENTS.md` source of truth and lean context budgets.)*

---

## Why not just paste everything into `AGENTS.md`?

Think of the context window as a small desk, and `AGENTS.md` as the sheet taped to the desk for **every single turn**:

- If you paste 100 lines of `gh issue` flags and folder rules into `AGENTS.md`, you pay for those lines even when you're just fixing a typo in CSS.
- Worse, if people keep editing a giant `AGENTS.md`, the front of the prompt keeps changing and breaks prompt caching.

**The pointer pattern fixes both:**
1. `AGENTS.md` gets **3 short lines** saying *where* the rules live.
2. `docs/agents/issue-tracker.md` and `docs/agents/domain.md` hold the actual commands and folder layouts.
3. Skills open those files **only on turns that touch tickets or architecture**.

---

## When to run it

- Once, the first time you use agent skills in a repo.
- Again only if you switch trackers (for example, moving from `.scratch/` markdown files to GitHub Issues or Linear).
- For small edits later, just edit `docs/agents/*.md` by hand—no need to re-run the skill.

---

## What a 30-second run looks like

### Case 1: Normal GitHub repo

1. You type:
   ```text
   /setup-skills
   ```
2. The agent checks `git remote -v`, `AGENTS.md`, `CLAUDE.md`, `docs/agents/`, and monorepo files first—without guessing.
3. It gives a 3-line summary and asks **one** question with the recommended answer first:
   > Found a GitHub remote (`origin`), no `AGENTS.md`, and single-repo layout.
   > Track issues and specs in **GitHub Issues via `gh`**? *(Recommended: yes — or pick Local `.scratch/` / Jira / Linear)*
4. You reply `yes` (and confirm whether you also want a 1-line `@AGENTS.md` pointer in `CLAUDE.md` if you use Claude Code).
5. It shows you the exact draft before writing a single byte, then writes the files on your OK.

### Case 2: Solo prototype or offline repo

Pass a hint right in the command if you already know what you want:

```text
/setup-skills local
```

Specs and numbered tickets stay local in `.scratch/<feature>/spec.md` and `.scratch/<feature>/issues/01-<slug>.md`. Nothing touches GitHub.

### Case 3: Jira, Linear, or internal tracker

```text
/setup-skills linear
```

Tell the agent in 2–3 plain lines how you fetch, create, and close tickets (for example via a CLI or MCP tool). It records your exact workflow in `docs/agents/issue-tracker.md` so every downstream skill follows it automatically.

---

## What lands on disk

```text
your-repo/
├── AGENTS.md                     # Single source of truth (adds ~5 lines under ## Agent skills)
├── CLAUDE.md                     # Optional 1-line pointer (@AGENTS.md) so Claude Code shares it
└── docs/
    └── agents/
        ├── issue-tracker.md      # Exact CLI / file rules for specs & tickets
        ├── domain.md             # Lazy rules for reading CONTEXT.md & docs/adr/
        └── triage-labels.md      # Written ONLY if a triage skill is installed
```

Notice what does **not** get created: no empty `CONTEXT.md` and no empty `docs/adr/`. Empty templates rot; domain and ADR skills create them later when you make your first real decision.

---

## Myths vs facts

| Myth | Fact |
| :--- | :--- |
| *"Keep separate `CLAUDE.md` and `AGENTS.md` files for each coding tool."* | Two instruction files drift within a week. Keep everything in `AGENTS.md` and point `CLAUDE.md` at `@AGENTS.md` in one line. |
| *"Put every CLI command in `AGENTS.md` so the agent never forgets."* | `AGENTS.md` loads on every turn. Put a 1-line pointer in `AGENTS.md` and keep detailed CLI flags in `docs/agents/issue-tracker.md`. |
| *"Scaffold `CONTEXT.md` and `docs/adr/` upfront so the structure is ready."* | Blank boilerplate distracts the model. Skills read `CONTEXT.md` and `docs/adr/` if present and stay quiet if they aren't there yet. |

---

## Rules of thumb

1. **Write down what the agent can't discover; leave out what it can.** It can read `git remote -v`; it cannot guess whether your team tracks work in GitHub Issues or Linear.
2. **Keep `AGENTS.md` short and still.** Rules at the top, stable across sessions, pointers for everything bulky.
3. **Edit `docs/agents/*.md` like normal code.** Review the diff, keep sentences tight, and commit only when you're happy with it.
