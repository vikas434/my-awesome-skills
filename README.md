# My Awesome Skills

A curated collection of reusable AI agent skills.

## Repository Structure

```text
.
├── .github/workflows/   # Automated CI secret & PII scanning
├── .githooks/           # Mandatory local pre-commit, commit-msg, and pre-push hooks
├── scripts/             # Security guardrail verification & hook installer
├── skills/              # Reusable agent skills (<skill-name>/SKILL.md)
├── .gitignore           # Deny-by-default allowlist configuration
├── .gitleaks.toml       # Secret & PII leak detection rules
└── SECURITY.md          # Privacy & zero-PII guardrail documentation
```

## Setup (Mandatory Before Committing)

Install and activate the local security hooks immediately after cloning:

```bash
./scripts/install-hooks.sh
```

Run the full secret & PII audit manually at any time:

```bash
./scripts/guardrails.sh --all
```

## Adding a Skill

1. Create a folder under `skills/<skill-name>/` with a `SKILL.md` file.
2. Only allowlisted text/code formats inside `skills/` are tracked (`.gitignore` denies everything else by default).
3. Never include real emails, usernames, local home paths, IPs, tokens, or personal data—use generic placeholders such as `<YOUR_API_KEY>`, `/path/to/project`, or `user@example.com`.
