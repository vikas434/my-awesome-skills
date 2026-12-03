# Domain & Architecture Docs

How skills read this repo's domain terms and past architecture decisions before changing code.

## Read lazily, stay quiet if missing

Before designing or reviewing a change, check:
1. **`CONTEXT.md`** at the repo root (or **`CONTEXT-MAP.md`** in a multi-context monorepo, opening only the `CONTEXT.md` for the area you're touching).
2. **`docs/adr/`** (and `src/<context>/docs/adr/` if present) — open only ADRs whose filenames touch your task.

If `CONTEXT.md` or `docs/adr/` does not exist yet, **keep going quietly**. Do not warn the user or scaffold empty placeholder files—domain and ADR skills create them only when real terms or decisions are settled.

## Layout

Single-context repo (default):

```text
.
├── CONTEXT.md
├── docs/adr/
│   └── 0001-short-decision-title.md
└── src/
```

Multi-context monorepo (only when `CONTEXT-MAP.md` exists at root):

```text
.
├── CONTEXT-MAP.md
├── docs/adr/                  # Repo-wide decisions
└── packages/
    └── <context>/
        ├── CONTEXT.md         # Terms for this domain only
        └── docs/adr/          # Decisions local to this domain
```

## Two hard rules

1. **Use exact repo terms:** when `CONTEXT.md` defines a word (and lists aliases to avoid), use that exact word in code, tests, specs, and commit messages.
2. **Never override an ADR silently:** if a plan conflicts with an existing ADR, call it out in one plain line (*"Conflicts with ADR-0002 — worth revisiting because..."*) and let the user decide.
