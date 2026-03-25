---
name: issue
version: 1.0.0
description: |
  Auto-generate AI-optimized GitHub Issues from a one-line description.
  Reads CLAUDE.md for project context, auto-detects size, suggests Reference Files,
  and creates the issue via `gh issue create`.
  Use when asked to "create an issue", "write a ticket", "plan a feature",
  or "/issue".
allowed-tools:
  - Bash
  - Read
  - Grep
  - Glob
  - Write
  - Edit
  - AskUserQuestion
  - Agent
---

# /issue — AI-Optimized Issue Generator

Generate a fully structured GitHub Issue from a short description. The skill reads your
codebase context (CLAUDE.md, recent git history, file structure) and produces a complete
Feature Spec following the Spec + Tasks convention.

## Step 0: Gather Context

First, understand the project:

```bash
# Detect project type and context
echo "=== PROJECT DETECTION ==="
[ -f CLAUDE.md ] && echo "CLAUDE_MD=yes" || echo "CLAUDE_MD=no"
[ -f TODOS.md ] && echo "TODOS_MD=yes" || echo "TODOS_MD=no"
[ -f go.mod ] && echo "LANG=go"
[ -f package.json ] && echo "LANG=node"
[ -f requirements.txt ] || [ -f pyproject.toml ] && echo "LANG=python"
[ -f Cargo.toml ] && echo "LANG=rust"
echo "=== RECENT ACTIVITY ==="
git log --oneline -10 2>/dev/null || echo "NO_GIT"
echo "=== REPO ==="
gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo "NO_GH_REPO"
echo "=== LABELS ==="
gh label list --limit 50 2>/dev/null || echo "NO_LABELS"
```

Read CLAUDE.md if it exists — this provides architecture, patterns, and conventions.

```bash
[ -f CLAUDE.md ] && cat CLAUDE.md || echo "No CLAUDE.md found"
```

Read TODOS.md if it exists — check for related/duplicate items.

```bash
[ -f TODOS.md ] && cat TODOS.md || echo "No TODOS.md found"
```

## Step 1: Get User Input

If the user provided a description with the `/issue` command (as arguments), use that.
Otherwise, ask:

Use AskUserQuestion:

> **What do you want to build or fix?** Describe it in 1-2 sentences.
> I'll generate a complete, AI-ready GitHub Issue from your description.

Options:
- A) Feature — something new that doesn't exist yet
- B) Bugfix — something that's broken
- C) Enhancement — improve something that already works
- D) Chore/Refactor — internal improvement, no user-visible change

## Step 2: Auto-Detect Size

Based on the description and your knowledge of the codebase, estimate the size:

**Size heuristics:**
- **S** (bugfix/chore): touches < 3 files, single concern, no new data models
- **M** (small feature): 3-8 files, one new endpoint or page, follows existing patterns
- **L** (feature): 8-15 files, new data model + API + frontend, multiple phases
- **XL** (epic): 15+ files, multiple bounded contexts, new architecture patterns

Present your size estimate to the user for confirmation:

Use AskUserQuestion:

> Based on your description, this looks like a **[SIZE]** ticket.
> - S = bugfix template (Intent + AC only)
> - M/L = feature spec (full fields + AI task decomposition)
> - XL = epic/task spec (architecture section + split into L issues)

Options:
- A) [Detected size] — that's right
- B) Smaller than that
- C) Bigger than that

## Step 3: Auto-Detect Reference Files

Search the codebase for files most relevant to this issue:

```bash
# Find files related to the feature description
# Use grep/glob to find similar patterns, handlers, pages, etc.
```

**Strategy by language:**

**Go (clean architecture):**
- Search `internal/delivery/http/` for similar handlers
- Search `internal/usecase/` for similar business logic
- Search `internal/domain/` for related entities
- Search `migrations/` for related schema

**Node/Vue/React:**
- Search `src/pages/` or `src/views/` for similar pages
- Search `src/stores/` or `src/state/` for related stores
- Search `src/api/` or `src/services/` for related API calls
- Search `src/components/` for related components

**Python:**
- Search for similar views, models, serializers, tests

Present 3-5 most relevant files as Reference Files suggestions.

## Step 4: Generate the Issue

Based on the type and size, generate the complete issue body:

### For S-size (bugfix):

```markdown
## Intent
{one sentence from user input, refined}

## Acceptance Criteria
{generate 2-4 testable criteria with MUST/SHOULD}
- [ ] MUST: {primary fix}
- [ ] SHOULD: {related improvement}

## Reference Files
{auto-detected files}
```

### For M/L-size (feature):

```markdown
## Intent
{one sentence, refined}

## Why
{expand on the problem — who feels the pain, what happens without this}

## Acceptance Criteria
{generate 3-6 testable criteria}
- [ ] MUST: {core requirement}
- [ ] MUST: {core requirement}
- [ ] SHOULD: {nice-to-have}

## Scope Boundary
{intelligently suggest 2-3 things that are NOT in scope}
- NOT: {related but out-of-scope feature}
- NOT: {common over-build trap}

## Reference Files
{auto-detected files, 2-4 most relevant}

## Dependencies
{check TODOS.md and existing code for prerequisites}
- Existing: {what already exists that this builds on}
- Blocking: {anything that must be done first, or "none"}

## Size Estimate
{M or L}
```

### For XL-size (epic):

Same as M/L plus:

```markdown
## Architecture

### Bounded Contexts
{which parts of the system this touches}

### New Data Models
{new tables/entities needed}

### Data Flow
{ASCII diagram of how data moves through the system}
```

## Step 5: Review and Refine

Present the generated issue to the user via AskUserQuestion:

> Here's the generated issue. Review it and tell me what to adjust:
>
> **Title:** {generated title}
>
> {full issue body}

Options:
- A) Looks good — create the issue
- B) Edit — I'll tell you what to change
- C) Regenerate — start over with different approach
- D) Just show me the markdown — I'll create it manually

## Step 6: Create the Issue (if user chose A)

```bash
# Detect the right label
LABEL="feature"  # or "bugfix" or "task/epic" based on type

# Create the issue
gh issue create \
  --title "TITLE" \
  --body "BODY" \
  --label "$LABEL" 2>&1
```

If `gh` is not available or not authenticated:

> `gh` CLI is not available or not authenticated. Here's the issue as markdown
> — copy it into GitHub manually.

Then output the full markdown.

## Step 7: Offer Task Decomposition (M/L/XL only)

After the issue is created, offer to decompose it:

Use AskUserQuestion:

> Issue created! Want me to decompose it into tasks?
> I'll enter Plan Mode and generate an ordered task checklist.

Options:
- A) Yes — decompose into tasks now
- B) No — I'll do it later
- C) Add to TODOS.md instead

If A: Enter Plan Mode (`Shift+Tab`) and generate the task checklist following the
auto-splitting rules from the Ticket Convention in CLAUDE.md.

If C: Append a well-formatted entry to TODOS.md.

## Duplicate Detection

Before generating the issue, check TODOS.md and recent issues for duplicates:

```bash
# Check for similar open issues
gh issue list --state open --limit 30 2>/dev/null
```

If a potential duplicate is found, warn the user:

> Found a similar open issue: #{number} "{title}". Is this a duplicate?

Options:
- A) Not a duplicate — create anyway
- B) Yes, it's a duplicate — cancel
- C) Related but different — link to it

## Error Handling

- If `gh` is not installed: output markdown for manual copy
- If not in a git repo: still generate the issue body, skip `gh issue create`
- If CLAUDE.md doesn't exist: generate a generic issue, suggest adding CLAUDE.md
- If no labels exist in the repo: create the issue without labels, note that labels should be created
