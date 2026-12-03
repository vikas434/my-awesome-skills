#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Hard Zero-PII & Secret Guardrail Scanner
# =============================================================================
# Modes:
#   --staged            Pre-commit check (git identity, staged paths, gitleaks, dynamic PII)
#   --commit-msg <file> Commit-msg check (gitleaks + dynamic PII on commit message)
#   --pre-push          Pre-push check (full history gitleaks, commit author emails, all files)
#   --all               Full local audit (all tracked files + git history)
#   --ci                CI audit (full history gitleaks + commit author emails + tracked files)

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

MODE="${1:---all}"
MSG_FILE="${2:-}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

fail() {
  echo -e "${RED}[GUARDRAIL BLOCKED]${NC} $1" >&2
  exit 1
}

info() {
  echo -e "${GREEN}[GUARDRAIL]${NC} $1"
}

require_gitleaks() {
  if ! command -v gitleaks >/dev/null 2>&1; then
    fail "gitleaks is REQUIRED but not installed. Install with 'brew install gitleaks' before committing or pushing."
  fi
}

# 1. Verify repository git commit identity uses GitHub noreply email
check_local_git_identity() {
  local email name global_name
  email="$(git config user.email || true)"
  name="$(git config user.name || true)"
  global_name="$(git config --global user.name || true)"

  if [[ -z "$email" ]]; then
    fail "git user.email is empty. Configure a GitHub @users.noreply.github.com email."
  fi
  if [[ ! "$email" =~ ^[A-Za-z0-9._+-]+@users\.noreply\.github\.com$ ]]; then
    fail "git user.email MUST be a privacy '@users.noreply.github.com' address (current email blocked to prevent PII leak in git history)."
  fi
  if [[ -z "$name" ]]; then
    fail "git user.name is empty. Set repo-local user.name to your public GitHub handle."
  fi
  if [[ -n "$global_name" && "$global_name" == *" "* && "$name" == "$global_name" ]]; then
    fail "git user.name matches your global full name. Set repo-local 'git config --local user.name <github-handle>' to avoid leaking your full name."
  fi
}

# 2. Verify all commits in git history use noreply emails
check_history_commit_identities() {
  if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    return 0
  fi

  local bad_commits
  bad_commits="$(git log --all --format='%h|%ae|%ce' | awk -F'|' '
    $2 !~ /@users\.noreply\.github\.com$/ || $3 !~ /@users\.noreply\.github\.com$/ {
      print $1
    }
  ')"

  if [[ -n "$bad_commits" ]]; then
    fail "Found commit(s) in history NOT using '@users.noreply.github.com' author/committer email: $(echo "$bad_commits" | tr '\n' ' ')"
  fi
}

# 3. Check file paths, sizes, and forbidden filenames even if someone runs `git add -f`
check_file_paths() {
  local files=("$@")
  if [[ ${#files[@]} -eq 0 ]]; then
    return 0
  fi

  for f in "${files[@]}"; do
    [[ -z "$f" ]] && continue
    [[ ! -e "$f" ]] && continue

    # Enforce strict allowlist of top-level paths
    case "$f" in
      .gitignore|.gitleaks.toml|README.md|SECURITY.md|LICENSE|Makefile|\
      .githooks/*|scripts/guardrails.sh|scripts/install-hooks.sh|\
      .github/workflows/*.yml|.github/workflows/*.yaml|\
      playbooks/*.md|playbooks/**/*.md|\
      skills/.gitkeep|skills/*)
        ;;
      *)
        fail "File '$f' is outside allowlisted repository paths (git add -f is blocked)."
        ;;
    esac

    # Block sensitive filename keywords anywhere (even via git add -f)
    local lower_f
    lower_f="$(printf '%s' "$f" | tr '[:upper:]' '[:lower:]')"
    if [[ "$lower_f" =~ (^|/)\.env($|\.) ]] || \
       [[ "$lower_f" =~ (secret|credential|password|passwd|apikey|api_key|api-key|token|private|personal|pii|confidential|cookie|session|oauth|\.pem$|\.key$|\.p12$|\.pfx$|\.kdbx$|\.db$|\.sqlite|\.csv$|\.pdf$|\.zip$|\.log$) ]]; then
      fail "File '$f' matches a forbidden sensitive filename/extension pattern."
    fi

    # Block oversized files (> 512 KB) to prevent accidental data dumps or media leaks
    local size
    size="$(wc -c < "$f" | tr -d ' ')"
    if [[ "$size" -gt 524288 ]]; then
      fail "File '$f' exceeds 512 KB ($size bytes). Large files/dumps are blocked."
    fi
  done
}

# 4. Dynamic local-machine PII & custom blocklist check (NEVER stores PII in repo!)
run_dynamic_pii_scan() {
  local scan_mode="$1"
  shift
  python3 - "$scan_mode" "$@" <<'PYEOF'
import os
import re
import subprocess
import sys

mode = sys.argv[1]
targets = sys.argv[2:]

# Gather local-machine identity tokens dynamically at runtime (never stored in repo)
patterns = []

def add_literal(label, val, word_boundary=False):
    if not val:
        return
    val = val.strip()
    if len(val) < 3:
        return
    # Do not flag generic CI runner names
    if val.lower() in {"runner", "ubuntu", "root", "admin", "github", "git", "user", "users", "home", "workspace"}:
        return
    escaped = re.escape(val)
    if word_boundary:
        rx = re.compile(rf"(?i)\b{escaped}\b")
    else:
        rx = re.compile(rf"(?i){escaped}")
    patterns.append((label, rx))

def git_cfg(scope_flag, key):
    try:
        out = subprocess.check_output(
            ["git", "config", scope_flag, key],
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        return out
    except Exception:
        return ""

# Local OS user, home path, hostname
os_user = os.environ.get("USER") or os.environ.get("USERNAME") or ""
os_home = os.environ.get("HOME") or ""
repo_user_name = git_cfg("--local", "user.name")
global_name = git_cfg("--global", "user.name")
global_email = git_cfg("--global", "user.email")

add_literal("local HOME directory path", os_home, word_boundary=False)
if os_user and os_user.lower() != repo_user_name.lower():
    add_literal("local OS username", os_user, word_boundary=True)
if global_email and not global_email.lower().endswith("@users.noreply.github.com"):
    add_literal("global Git email", global_email, word_boundary=False)
if global_name and global_name.lower() != repo_user_name.lower():
    add_literal("global Git full name", global_name, word_boundary=True)
    for part in global_name.split():
        if len(part) >= 4 and part.lower() != repo_user_name.lower():
            add_literal("global Git name token", part, word_boundary=True)

for host_cmd in (["scutil", "--get", "LocalHostName"], ["scutil", "--get", "ComputerName"], ["hostname", "-s"]):
    try:
        h = subprocess.check_output(host_cmd, stderr=subprocess.DEVNULL, text=True).strip()
        if h and len(h) >= 4 and h.lower() not in {"localhost"}:
            add_literal("local machine hostname", h, word_boundary=True)
    except Exception:
        pass

# Optional untracked user-defined PII blocklist inside .git/info/pii-blocklist.txt
blocklist_file = os.path.join(".git", "info", "pii-blocklist.txt")
if os.path.isfile(blocklist_file):
    with open(blocklist_file, "r", encoding="utf-8", errors="ignore") as bf:
        for line in bf:
            term = line.strip()
            if term and not term.startswith("#"):
                add_literal("custom .git/info/pii-blocklist.txt entry", term, word_boundary=False)

# Also enforce universal regexes for home paths & non-example emails (works in CI too!)
universal_checks = [
    (
        "local home directory path",
        re.compile(r"(/(?:Users|home)/[A-Za-z0-9][A-Za-z0-9._-]{1,63}(?:/|[\"\'\s]|$)|[A-Za-z]:\\Users\\[A-Za-z0-9][A-Za-z0-9._-]{1,63})"),
        None,
    ),
    (
        "non-placeholder email address",
        re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,24}"),
        re.compile(r"(?i)@(example\.(com|org|net)|test\.com|localhost\.localdomain|users\.noreply\.github\.com)$"),
    ),
]

violations = []

def scan_text(source_label, text, skip_universal=False):
    for lineno, line in enumerate(text.splitlines(), start=1):
        for label, rx in patterns:
            if rx.search(line):
                violations.append(f"{source_label}:{lineno} matched {label} [REDACTED]")
        if not skip_universal:
            for label, rx, allow_rx in universal_checks:
                for m in rx.finditer(line):
                    val = m.group(0)
                    if allow_rx and allow_rx.search(val):
                        continue
                    violations.append(f"{source_label}:{lineno} matched {label} [REDACTED]")

if mode == "files":
    for path in targets:
        if not path or not os.path.isfile(path):
            continue
        # .gitleaks.toml and scripts/guardrails.sh contain the regex definitions themselves,
        # so skip universal regex self-matching on those two files ONLY (still scan them for dynamic local PII!)
        skip_univ = path in {".gitleaks.toml", "scripts/guardrails.sh"}
        try:
            with open(path, "r", encoding="utf-8") as fh:
                content = fh.read()
        except UnicodeDecodeError:
            violations.append(f"{path}: binary/non-UTF8 files are blocked from this repository")
            continue
        scan_text(path, content, skip_universal=skip_univ)

elif mode == "commit-msg":
    msg_path = targets[0]
    with open(msg_path, "r", encoding="utf-8", errors="replace") as fh:
        # Ignore git comment lines starting with '#'
        cleaned = "\n".join(l for l in fh.read().splitlines() if not l.startswith("#"))
    scan_text("COMMIT_MSG", cleaned, skip_universal=False)

elif mode == "history-messages":
    proc = subprocess.run(["git", "rev-parse", "--verify", "HEAD"], capture_output=True)
    if proc.returncode == 0:
        log_out = subprocess.check_output(["git", "log", "--all", "--format=%h %B"], text=True)
        scan_text("GIT_LOG", log_out, skip_universal=False)

if violations:
    for v in violations[:20]:
        print(f"  - {v}", file=sys.stderr)
    sys.exit(1)
PYEOF
}

case "$MODE" in
  --staged)
    require_gitleaks
    check_local_git_identity

    STAGED_FILES=()
    while IFS= read -r line; do
      [[ -n "$line" ]] && STAGED_FILES+=("$line")
    done < <(git diff --cached --name-only --diff-filter=ACMR)

    if [[ ${#STAGED_FILES[@]} -eq 0 ]]; then
      info "No staged files to scan."
      exit 0
    fi

    check_file_paths "${STAGED_FILES[@]}"
    gitleaks protect --staged --redact --config .gitleaks.toml --no-banner || \
      fail "Gitleaks detected a secret or PII pattern in staged changes!"
    run_dynamic_pii_scan files "${STAGED_FILES[@]}" || \
      fail "Dynamic PII guardrail blocked personal/machine data in staged files!"
    info "Pre-commit secret & zero-PII checks passed (${#STAGED_FILES[@]} file(s) verified)."
    ;;

  --commit-msg)
    require_gitleaks
    [[ -z "$MSG_FILE" || ! -f "$MSG_FILE" ]] && fail "Commit message file missing."
    grep -v '^#' "$MSG_FILE" | gitleaks stdin --redact --config .gitleaks.toml --no-banner || \
      fail "Gitleaks detected a secret or PII pattern in commit message!"
    run_dynamic_pii_scan commit-msg "$MSG_FILE" || \
      fail "Dynamic PII guardrail blocked personal/machine data in commit message!"
    ;;

  --pre-push|--all)
    require_gitleaks
    check_local_git_identity
    check_history_commit_identities

    TRACKED_FILES=()
    while IFS= read -r line; do
      [[ -n "$line" ]] && TRACKED_FILES+=("$line")
    done < <(git ls-files)

    if [[ ${#TRACKED_FILES[@]} -gt 0 ]]; then
      check_file_paths "${TRACKED_FILES[@]}"
      run_dynamic_pii_scan files "${TRACKED_FILES[@]}" || \
        fail "Dynamic PII guardrail blocked personal/machine data in tracked files!"
    fi

    run_dynamic_pii_scan history-messages || \
      fail "Dynamic PII guardrail blocked personal/machine data in commit history!"

    if git rev-parse --verify HEAD >/dev/null 2>&1; then
      gitleaks git --redact --config .gitleaks.toml --no-banner . || \
        fail "Gitleaks detected a secret or PII pattern in git history!"
    fi
    gitleaks dir --redact --config .gitleaks.toml --no-banner . || \
      fail "Gitleaks detected a secret or PII pattern in working directory!"

    info "Full repository secret & zero-PII audit passed."
    ;;

  --ci)
    require_gitleaks
    check_history_commit_identities

    TRACKED_FILES=()
    while IFS= read -r line; do
      [[ -n "$line" ]] && TRACKED_FILES+=("$line")
    done < <(git ls-files)

    check_file_paths "${TRACKED_FILES[@]}"
    run_dynamic_pii_scan files "${TRACKED_FILES[@]}" || \
      fail "PII guardrail failed on tracked files!"
    run_dynamic_pii_scan history-messages || \
      fail "PII guardrail failed on commit messages!"
    gitleaks git --redact --config .gitleaks.toml --no-banner . || \
      fail "Gitleaks failed on git history!"
    info "CI secret & zero-PII audit passed."
    ;;

  *)
    fail "Unknown mode: $MODE"
    ;;
esac
