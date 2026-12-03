# Issue Tracker: Local Markdown

Specs and tickets for this repo live as plain markdown files inside `.scratch/`. Nothing leaves the machine unless you commit it.

## Layout

```text
.scratch/
└── <feature-slug>/
    ├── spec.md                  # Problem, goal, constraints, and acceptance criteria
    └── issues/
        ├── 01-<short-slug>.md   # One ticket per file, numbered in order
        └── 02-<short-slug>.md
```

## Ticket format

Keep each ticket file short and scannable:

```markdown
# <Title>
Status: open | claimed | resolved
Blocked by: none (or 01, 02)

## Goal
<What changes when this ticket is done>

## Notes / Comments
```

## Skill translations

- **"Publish to the issue tracker"** -> create `.scratch/<feature-slug>/spec.md` or the next numbered file under `.scratch/<feature-slug>/issues/`.
- **"Fetch the ticket"** -> read the markdown file at that path.
- **"Claim / resolve a ticket"** -> update the `Status:` line at the top and append the outcome under `## Notes / Comments`.
