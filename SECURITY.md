# Security & Zero-PII Guardrails

This public repository enforces strict, multi-layered guardrails so secrets, credentials, machine metadata, and Personally Identifiable Information (PII) can never be committed or pushed.

## Defense-in-Depth Layers

1. **Deny-by-Default `.gitignore`**
   - Starts with `*` (ignores every file in the repository by default).
   - Explicitly allowlists only repository configuration and safe skill text/code extensions inside `skills/`.
   - Force-re-ignores sensitive filenames (`*secret*`, `*token*`, `*credential*`, `*private*`, `*pii*`, `.env*`, keys, databases, logs, dumps, and local agent state directories) even inside `skills/`.

2. **Anonymous Git Commit Identity**
   - Commits must use a GitHub `@users.noreply.github.com` email address.
   - Local hooks and CI reject commits authored with personal email addresses.

3. **Gitleaks Secret & PII Scanning (`.gitleaks.toml`)**
   - Extends Gitleaks' built-in secret rules with custom detectors for:
     - Non-placeholder email addresses
     - Local OS home directory paths (`/Users/...`, `/home/...`, `C:\Users\...`)
     - Phone numbers, national/tax IDs, payment cards, and private/personal IP addresses
     - Bearer tokens, cookies, webhook URLs, and private keys

4. **Dynamic Local Identity Blocker (`scripts/guardrails.sh`)**
   - Automatically inspects the local machine environment (`$USER`, `$HOME`, hostname, and global Git `user.name` / `user.email`, plus optional `.git/info/pii-blocklist.txt` stored exclusively inside untracked `.git/info/`) and blocks any staged file, tracked file, or commit message containing them.

5. **Hard Git Hooks (`.githooks/`)**
   - `pre-commit`: Fails closed if `gitleaks` is missing, checks Git author identity, runs `gitleaks protect --staged --redact`, and runs `scripts/guardrails.sh --staged`.
   - `commit-msg`: Blocks commit messages containing secrets, emails, home paths, or local user identifiers.
   - `pre-push`: Scans full commit history (`gitleaks git --redact`), verifies every commit uses a `noreply` email, and audits all tracked files.

6. **GitHub Actions CI + GitHub Push Protection**
   - `.github/workflows/security-guardrails.yml` re-verifies full history, commit metadata, and tracked files on every push and pull request.
