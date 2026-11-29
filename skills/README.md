# Skills Directory & Folder Mapping

Skills in this repository are organized by domain under `skills/<category>/<skill-name>/`, following the multi-agent `SKILL.md` standard (compatible with Claude Code, Antigravity / Gemini, Codex, Cursor, and `npx skills`).

Each category folder distinguishes between:
- **User-invoked skills** (`disable-model-invocation: true` / `allow_implicit_invocation: false`): explicit slash-command workflows you trigger intentionally (e.g., `/teach`).
- **Model-invoked skills**: background or task-triggered capabilities the agent reaches for automatically when matching task context arises.

## Folder Taxonomy

| Folder | Scope & What Goes Here | Example Skills |
| :--- | :--- | :--- |
| [`learning/`](./learning/README.md) | Stateful teaching workspaces, concept mastery, mental models, and reverse-engineering | `teach`, `teach-concept`, `reverse-engineer-anything` |
| [`engineering/`](./engineering/README.md) | Software architecture, TDD, debugging, code review, specs, evals, and agent harnesses | `tdd`, `code-review`, `codebase-design`, `diagnosing-bugs`, `eval-harness` |
| [`productivity/`](./productivity/README.md) | Design grilling, context compaction/handoffs, verification loops, research, and notes | `grill-me`, `grilling`, `handoff`, `strategic-compact`, `obsidian-markdown` |
| [`content/`](./content/README.md) | Technical writing, architecture diagrams, slide decks, and video/episode production | `diagram-design`, `excalidraw-diagram`, `article-writing`, `make-episode`, `face-explainer` |
| [`in-progress/`](./in-progress/README.md) | Experimental or draft skills being tested before promotion to a main category | Draft / incubator skills |

## Anatomy of a Skill Folder

```text
skills/<category>/<skill-name>/
├── SKILL.md              # Required: YAML frontmatter (name, description, invocation policy) + instructions
├── *-FORMAT.md           # Optional: companion templates or output schemas referenced by SKILL.md
├── agents/
│   └── openai.yaml       # Optional: Codex / OpenAI agent UI metadata & implicit invocation policy
├── references/           # Optional: deep reference docs loaded on demand
└── scripts/              # Optional: deterministic helper scripts (sanitized, zero hardcoded paths/PII)
```

## Pre-Publish Sanitization Checklist

Before adding or migrating any skill into `skills/<category>/<skill-name>/`:
1. Remove any personal names, usernames, local paths (`/Users/...`), emails, or project-private story notes—replace with generic placeholders.
2. Verify relative links inside `SKILL.md` resolve cleanly within the skill folder.
3. Run `./scripts/guardrails.sh --all` locally before committing.
