# AI-Optimized Ticket Convention

A thinking framework for writing GitHub Issues that AI coding agents (Claude Code, Copilot, Cursor) can understand, review, and implement effectively.

## The Two-Layer System

**Layer 1 (human writes):** Feature Spec — structured fields that eliminate AI guesswork
**Layer 2 (AI generates):** Task checklist with dependency ordering — human approves before coding

The human writes *what* and *why*. The AI generates *how*. The human approves before a single line of code is written.

## Setup

### Option A: Commands (recommended — zero install, per-project)

Copy the commands into your repo's `.claude/commands/` directory:

```bash
mkdir -p your-repo/.claude/commands
cp github-issue-templates/commands/*.md your-repo/.claude/commands/
```

Then in Claude Code:
- `/issue add fund tracking for groups` — generates a full feature spec
- `/review-issue #42` — scores the issue and offers to fix missing fields

Commands are per-project, committed to git, and your team gets them automatically.

### Option B: Skills (global — works across all projects)

```bash
bash github-issue-templates/install.sh
```

Skills install globally to `~/.claude/skills/` and work in every project.

### Option C: Manual setup (templates only)

1. Copy the templates into your repo:
   ```bash
   cp -r github-issue-templates/templates/.github/ your-repo/.github/
   ```
2. Create these labels in your GitHub repo: `bugfix`, `feature`, `task/epic`
3. Add the Ticket Convention section to your `CLAUDE.md` (see examples in GroupOps repos)

## Templates

| Template | Size | When to use | Fields |
|----------|------|-------------|--------|
| **bugfix.md** | S | Quick fixes, < 1 session | Intent, AC, Reference Files |
| **feature-spec.md** | M/L | New features, enhancements | Intent, Why, AC, Scope Boundary, Reference Files, Dependencies, Size |
| **task-spec.md** | XL | Multi-feature systems | All M/L fields + Architecture section |

## Why Each Field Matters

| Field | Why AI Needs It | What Happens Without It |
|-------|----------------|------------------------|
| **Intent** | One sentence = the "north star" AI checks against | AI builds something adjacent but wrong |
| **Why** | Helps AI make tradeoff decisions | AI can't prioritize when scope conflicts arise |
| **Acceptance Criteria** | Testable checkboxes = definition of done | AI doesn't know when to stop |
| **Scope Boundary** | Prevents over-building | AI adds features "because it's better" |
| **Reference Files** | Points to specific files to follow | AI invents new patterns that clash with codebase |
| **Dependencies** | Tells AI what already exists | AI recreates existing infrastructure |
| **Size Estimate** | Helps AI judge decomposition granularity | AI generates 2 tasks for an XL feature |

## Acceptance Criteria Format

Use `MUST:` for required behavior, `SHOULD:` for nice-to-have:

```markdown
- [ ] MUST: API endpoint returns paginated activity events for a group
- [ ] MUST: Frontend page shows timeline with infinite scroll
- [ ] SHOULD: Filter by event type
```

AI treats MUST items as required and SHOULD items as stretch goals.

## Auto-Splitting Rules

When AI decomposes a Feature Spec into tasks (in Plan Mode), it should follow these rules:

1. **Database before backend before frontend** — natural dependency order
2. **Each task = one logical change** — however many files the architecture requires. In clean architecture, one endpoint = handler + usecase + repo + domain + DTO. That's ONE task, not five.
3. **Each task has a clear "done" signal** — test passes, endpoint returns data, page renders
4. **No task depends on more than 2 prior tasks** — guideline. If violated, check for a missing intermediate task.
5. **Tests are tasks, not afterthoughts** — they appear in the plan alongside feature code

## Using with Claude Code

1. Write your Feature Spec as a GitHub Issue using the template
2. In Claude Code, press `Shift+Tab` to enter Plan Mode
3. Paste or reference the spec, ask AI to decompose into tasks
4. Review the task checklist — reorder, remove, or add tasks
5. Approve, then implement tasks in order, each in its own commit
6. For XL features, store the task checklist in `docs/specs/{feature}-tasks.md`

## Anti-Patterns

| Anti-Pattern | Why It Fails | Do This Instead |
|-------------|-------------|-----------------|
| "Build the activity timeline feature" | Zero context — AI guesses everything | Use the full Feature Spec template |
| AC without MUST/SHOULD | AI treats everything as required, over-builds | Prioritize with MUST vs SHOULD |
| No Scope Boundary | AI adds "nice to have" features | Explicitly state what's NOT in scope |
| Reference Files pointing to outdated code | AI copies bad patterns | Point to your best, most recent files |
| Tasks without dependency order | AI implements frontend before backend | Always order: DB > Backend > Frontend |
| One giant task for a large feature | AI loses context, makes mistakes | Decompose into logical-change-sized tasks |

## Examples

See the `examples/` directory for worked examples using real GroupOps features:
- `bugfix-example.md` — Currency formatting bug (S-size)
- `feature-spec-example.md` — Activity Timeline (L-size)
- `task-spec-example.md` — Fund Management system (XL-size)
