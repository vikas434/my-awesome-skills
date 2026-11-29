#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

chmod +x scripts/guardrails.sh scripts/install-hooks.sh .githooks/pre-commit .githooks/commit-msg .githooks/pre-push
git config --local core.hooksPath .githooks

if ! command -v gitleaks >/dev/null 2>&1; then
  echo "WARNING: gitleaks is not installed yet. Install it via: brew install gitleaks" >&2
  exit 1
fi

# Create optional local-only PII blocklist template inside untracked .git/info/
mkdir -p .git/info
if [[ ! -f .git/info/pii-blocklist.txt ]]; then
  cat > .git/info/pii-blocklist.txt <<'EOF'
# Local-only PII blocklist (lives inside .git/info/, NEVER tracked or pushed to Git).
# Add one sensitive term per line (company names, project codenames, phone numbers, etc.).
EOF
fi

echo "Git hooks activated (.githooks) and gitleaks verified."
echo "Optional custom blocklist ready at .git/info/pii-blocklist.txt (untracked)."
