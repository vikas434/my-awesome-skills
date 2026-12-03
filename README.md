# My Awesome Skills

A curated collection of reusable AI agent skills and plain-English playbooks for learning, engineering, productivity, and technical content creation—built to work across Claude Code, Antigravity / Gemini, Codex, Pi, Hermes, and Cursor.

## Skills Catalog & Folder Mapping

All skills live under [`skills/<category>/<skill-name>/`](./skills/README.md), paired with step-by-step field guides in [`playbooks/`](./playbooks/README.md):

```text
.
├── playbooks/               # Plain-English guides on how and when to use each skill
│   └── 01-setup-skills.md   # How to wire up any repo with lean AGENTS.md pointers
└── skills/
    ├── learning/            # Stateful teaching workspaces, concept mastery & reverse-engineering
    │   └── teach/           # /teach — Multi-session interactive learning workspace
    ├── engineering/         # Architecture, deep modules, TDD, debugging, reviews & evals
    │   └── setup-skills/    # /setup-skills — One-time repo tracker & AGENTS.md setup
    ├── productivity/        # Design grilling, context handoffs, research & knowledge workflows
    ├── content/             # Technical writing, diagrams, slides & video/episode production
    └── in-progress/         # Experimental / draft skills under active iteration
```

### Available Skills

#### [Engineering](./skills/engineering/README.md)
- **[`setup-skills`](./skills/engineering/setup-skills/SKILL.md)** *(user-invoked: `/setup-skills` · [Playbook](./playbooks/01-setup-skills.md))* — Wire up a repo once so skills know where issues, specs, and domain/ADR docs live, using 1-line pointers in `AGENTS.md` and full rules in `docs/agents/*.md`. *(Inspired by Matt Pocock's `setup-matt-pocock-skills`.)*

#### [Learning](./skills/learning/README.md)
- **[`teach`](./skills/learning/teach/SKILL.md)** *(user-invoked: `/teach`)* — Turn the current directory into a stateful multi-session teaching workspace (`MISSION.md`, `RESOURCES.md`, `./lessons/*.html`, `./reference/*.html`, `./learning-records/*.md`) grounded in retrieval practice and the learner's zone of proximal development.

## Installation

### Via `skills.sh` CLI

```bash
# Install a specific skill (e.g., setup-skills or teach)
npx skills add vikas434/my-awesome-skills --skill setup-skills

# Or browse and select skills interactively
npx skills add vikas434/my-awesome-skills
```

### Manual Symlink / Copy

Copy or symlink any `skills/<category>/<skill-name>` folder into your agent's skill directory:
- **Antigravity / Gemini**: `~/.gemini/config/skills/<skill-name>`
- **Claude Code**: `~/.claude/skills/<skill-name>`
- **Codex / Universal `.agents`**: `~/.agents/skills/<skill-name>`

## Contributing & Security Guardrails

This repository enforces strict, deny-by-default `.gitignore` rules, Gitleaks secret scanning, and dynamic zero-PII hooks (see [SECURITY.md](./SECURITY.md)).

1. Activate hooks immediately after cloning:
   ```bash
   ./scripts/install-hooks.sh
   ```
2. Place new skills in the matching category under `skills/<category>/<skill-name>/SKILL.md` (see [skills/README.md](./skills/README.md)).
3. Run the full secret & zero-PII audit before committing:
   ```bash
   ./scripts/guardrails.sh --all
   ```
