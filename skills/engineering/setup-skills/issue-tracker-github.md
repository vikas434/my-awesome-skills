# Issue Tracker: GitHub Issues

Specs, bugs, and implementation tickets for this repo live in GitHub Issues. Use the `gh` CLI (it picks up the repo automatically from `git remote -v`).

## Everyday commands

- **Create an issue:** `gh issue create --title "..." --body "..."` (use a heredoc for multi-line bodies)
- **Read one issue + comments:** `gh issue view <number> --comments`
- **List open issues (clean JSON):**
  `gh issue list --state open --json number,title,labels --jq '.[] | {number, title, labels: [.labels[].name]}'`
- **Comment:** `gh issue comment <number> --body "..."`
- **Add / remove labels:** `gh issue edit <number> --add-label "..." --remove-label "..."`
- **Claim work:** `gh issue edit <number> --add-assignee @me`
- **Close with summary:** `gh issue close <number> --comment "..."`

## Skill translations

- **"Publish to the issue tracker"** -> create a GitHub issue (`gh issue create`).
- **"Fetch the ticket"** -> run `gh issue view <number> --comments`.
- **"Blocked by another ticket"** -> add `Blocked by: #<number>` at the top of the issue body (or use native GitHub issue dependencies when enabled on the repo). A ticket is ready only when every blocker is closed.

## External PRs in triage

**PRs in triage queue:** `no` *(flip to `yes` only if external PRs should be triaged alongside issues via `gh pr view` / `gh pr list`)*.
