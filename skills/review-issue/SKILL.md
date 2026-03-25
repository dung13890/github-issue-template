---
name: review-issue
version: 1.0.0
description: |
  Review a GitHub Issue for AI-readiness. Scores each field, identifies gaps,
  and offers to fix missing fields by scanning the codebase.
  Use when asked to "review issue", "check this ticket", "is this issue ready",
  or "/review-issue".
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

# /review-issue — AI-Readiness Issue Reviewer

Review an existing GitHub Issue against the Spec + Tasks convention. Score each field,
identify what's missing, and offer to fill in gaps automatically by scanning the codebase.

## Step 0: Gather Context

```bash
echo "=== PROJECT DETECTION ==="
[ -f CLAUDE.md ] && echo "CLAUDE_MD=yes" || echo "CLAUDE_MD=no"
[ -f TODOS.md ] && echo "TODOS_MD=yes" || echo "TODOS_MD=no"
[ -f go.mod ] && echo "LANG=go"
[ -f package.json ] && echo "LANG=node"
[ -f requirements.txt ] || [ -f pyproject.toml ] && echo "LANG=python"
[ -f Cargo.toml ] && echo "LANG=rust"
echo "=== REPO ==="
gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo "NO_GH_REPO"
```

Read CLAUDE.md if it exists — needed for scoring Reference Files relevance and suggesting fixes.

## Step 1: Get the Issue

If the user provided an issue number with the command (e.g., `/review-issue 42` or `/review-issue #42`),
fetch it directly. If a URL was given, extract the issue number.

```bash
# Fetch the issue
gh issue view ISSUE_NUMBER --json title,body,labels,state,assignees 2>/dev/null
```

If no issue number was provided, ask:

Use AskUserQuestion:

> Which issue should I review? You can provide:
> - An issue number (e.g., `42` or `#42`)
> - A GitHub URL
> - Or paste the issue body directly

Options:
- A) I'll type the issue number
- B) Let me paste the issue body
- C) Review the most recent open issue

If C:
```bash
gh issue list --state open --limit 1 --json number,title -q '.[0]' 2>/dev/null
```

If `gh` is not available: ask the user to paste the issue body directly.

## Step 2: Detect Issue Type and Size

Analyze the issue content to determine what type it is:

**Type detection heuristics:**
- Contains words like "bug", "broken", "fix", "error", "crash" → **bugfix**
- Contains words like "add", "create", "implement", "new" → **feature**
- Contains words like "improve", "update", "enhance", "optimize" → **enhancement**
- Contains words like "refactor", "clean up", "migrate", "upgrade" → **chore**

**Size detection heuristics:**
- Short description, single concern, obvious fix → **S**
- Mentions one new endpoint/page/component → **M**
- Mentions new data model + API + frontend → **L**
- Mentions multiple systems, architecture changes, "phase 1/2/3" → **XL**

## Step 3: Score the Issue

Score each field on a 3-point scale:

| Score | Meaning |
|-------|---------|
| ✓ (2) | Present and high quality — clear, specific, actionable |
| △ (1) | Present but weak — vague, incomplete, or poorly formatted |
| ✗ (0) | Missing entirely |

### Scoring Rubric

**Intent** (all sizes)
- ✓ One clear sentence describing what should exist/work after completion
- △ Multiple sentences, or describes the problem instead of the outcome
- ✗ No clear statement of what "done" looks like

**Why** (M/L/XL only)
- ✓ Explains who has the problem, what pain it causes, what happens without this
- △ Generic motivation ("would be nice to have") or just restates the intent
- ✗ Missing — no explanation of why this matters

**Acceptance Criteria** (all sizes)
- ✓ Checkboxes with MUST/SHOULD priority, each independently testable
- △ Has criteria but no priority markers, or criteria are vague/untestable
- ✗ No acceptance criteria at all

**Scope Boundary** (M/L/XL only)
- ✓ Explicitly lists 2+ things that are NOT in scope
- △ Has one NOT item, or scope is implied but not explicit
- ✗ Missing — AI will likely over-build

**Reference Files** (all sizes, optional for S)
- ✓ 1-3 specific file paths pointing to patterns AI should follow
- △ Mentions general areas ("the handler layer") but no specific files
- ✗ Missing — AI will guess which patterns to follow

**Dependencies** (M/L/XL only)
- ✓ Lists what already exists and what blocks this work
- △ Mentions some dependencies but incomplete
- ✗ Missing — AI may recreate existing infrastructure

**Size Estimate** (M/L/XL only)
- ✓ Explicit S/M/L/XL with file count guidance
- △ Implied by description but not stated
- ✗ Missing — AI can't judge decomposition granularity

**Architecture** (XL only)
- ✓ Bounded contexts, new data models, and data flow described
- △ Partial — mentions some components but not the full picture
- ✗ Missing — AI can't split into L issues effectively

### Calculate Total Score

**For S-size (bugfix):** Score out of 6 (Intent + AC + Reference Files, each max 2)
**For M/L-size (feature):** Score out of 14 (7 fields × 2)
**For XL-size (epic):** Score out of 16 (8 fields × 2)

**AI-Ready Rating:**
- **9-10/10**: Ship it — AI can start immediately
- **7-8/10**: Good — minor gaps, AI will ask 1-2 clarifying questions
- **5-6/10**: Weak — AI will struggle, expect wrong-direction starts
- **1-4/10**: Not ready — AI will guess on most things, high rework risk

## Step 4: Present the Scorecard

Display the scorecard in a clear format:

```
╔══════════════════════════════════════════════════════════╗
║              ISSUE REVIEW: #{number}                     ║
║              "{title}"                                   ║
╠══════════════════════════════════════════════════════════╣
║  Detected: {type} | Size: {size}                         ║
╠══════════════════════════════════════════════════════════╣
║                                                          ║
║  Intent:          {✓/△/✗}  {one-line explanation}        ║
║  Why:             {✓/△/✗}  {one-line explanation}        ║
║  Acceptance:      {✓/△/✗}  {one-line explanation}        ║
║  Scope Boundary:  {✓/△/✗}  {one-line explanation}        ║
║  Reference Files: {✓/△/✗}  {one-line explanation}        ║
║  Dependencies:    {✓/△/✗}  {one-line explanation}        ║
║  Size Estimate:   {✓/△/✗}  {one-line explanation}        ║
║  Architecture:    {✓/△/✗}  {one-line explanation}        ║
║                                                          ║
╠══════════════════════════════════════════════════════════╣
║  AI-READY SCORE: {X}/10                                  ║
║                                                          ║
║  Missing: {list of ✗ fields}                             ║
║  Weak:    {list of △ fields}                             ║
╚══════════════════════════════════════════════════════════╝
```

For fields that don't apply to the detected size, show `—` (not scored).

## Step 5: Offer to Fix

If the score is below 8/10, offer to fix the gaps:

Use AskUserQuestion:

> This issue scores **{X}/10** for AI-readiness. I can fill in the missing fields
> by scanning the codebase. What would you like to do?

Options:
- A) Fix all gaps — generate missing fields and update the issue
- B) Fix and show me first — generate fixes but let me review before updating
- C) Just show suggestions — don't update anything
- D) It's fine as-is — skip

### If A or B: Generate Fixes

For each missing or weak field, generate content:

**Missing Intent:** Extract from the issue title + body. Refine into one clear sentence.

**Missing Why:** Infer from context. If the issue mentions a user complaint, quote it.
If it's a technical improvement, explain the pain point.

**Weak/Missing Acceptance Criteria:**
- Read the issue description and extract testable requirements
- Add MUST/SHOULD priority markers
- Ensure each criterion is independently verifiable

**Missing Scope Boundary:**
- Look at what the issue describes and identify natural boundaries
- Check TODOS.md for related features that should NOT be included
- Add 2-3 NOT items based on common over-build patterns for this type of feature

**Missing Reference Files:**
- Scan the codebase for files most relevant to this issue
- For Go: search `internal/delivery/http/`, `internal/usecase/`, `internal/domain/`
- For Vue/React: search `src/pages/`, `src/stores/`, `src/api/`, `src/components/`
- For Python: search for views, models, serializers
- Present the top 2-4 most relevant files

```bash
# Example: find handlers related to the issue topic
grep -rl "keyword_from_issue" internal/delivery/http/ 2>/dev/null | head -5
grep -rl "keyword_from_issue" src/pages/ 2>/dev/null | head -5
```

**Missing Dependencies:**
- Check TODOS.md for prerequisite features
- Search the codebase for existing infrastructure the feature builds on
- List what already exists

**Missing Size Estimate:**
- Count the files that would need to change based on the feature description
- Map to S/M/L/XL

**Missing Architecture (XL only):**
- Analyze the feature to identify bounded contexts
- List new data models needed
- Sketch a data flow

### Present Fixes

If user chose B (review first), show the proposed additions:

```markdown
## Proposed additions to issue #{number}:

### + Why
{generated content}

### + Scope Boundary
- NOT: {item 1}
- NOT: {item 2}

### + Reference Files
- `path/to/relevant/file.go`
- `path/to/another/file.vue`

### ~ Acceptance Criteria (upgraded)
- [ ] MUST: {existing criterion, now with priority}
- [ ] MUST: {new criterion}
- [ ] SHOULD: {existing criterion, deprioritized}
```

Use AskUserQuestion:

> Here are the proposed fixes. Apply them?

Options:
- A) Apply all
- B) Let me edit first — I'll tell you what to change
- C) Cancel — don't update the issue

## Step 6: Update the Issue

If the user approved fixes:

```bash
# Get current issue body
CURRENT_BODY=$(gh issue view ISSUE_NUMBER --json body -q .body)

# Update with new body
gh issue edit ISSUE_NUMBER --body "NEW_BODY" 2>&1
```

Build the new body by:
1. Keeping all existing content that's already good
2. Adding missing sections in the correct order
3. Upgrading weak sections (e.g., adding MUST/SHOULD to existing AC)
4. Preserving any custom content the author added outside the template fields

**Section order in the updated body:**
1. Intent
2. Why
3. Acceptance Criteria
4. Scope Boundary
5. Reference Files
6. Dependencies
7. Size Estimate
8. Architecture (XL only)
9. Any original content that doesn't fit the template (preserved at the bottom)

After updating, display:

> Issue #{number} updated. New AI-ready score: **{new_score}/10**

## Step 7: Offer Next Steps

Use AskUserQuestion:

> Issue is now AI-ready. What's next?

Options:
- A) Decompose into tasks — enter Plan Mode and generate a task checklist
- B) Start implementing — work on this issue now
- C) Review another issue
- D) Done

If C: loop back to Step 1.

## Batch Review Mode

If the user says "review all open issues" or provides multiple issue numbers:

```bash
gh issue list --state open --json number,title,body --limit 30 2>/dev/null
```

Score each issue and present a summary table:

```
ISSUE REVIEW SUMMARY
═══════════════════════════════════════════════════════════
 #   Title                          Type     Size  Score
───  ─────                          ────     ────  ─────
 42  Fix currency formatting        bugfix   S     7/10
 38  Add activity timeline          feature  L     4/10 ⚠
 35  Fund management system         epic     XL    3/10 ⚠
 31  Refactor auth middleware        chore    M     8/10
═══════════════════════════════════════════════════════════
 Average: 5.5/10 | Issues needing work: 2
```

Then offer:

> 2 issues need improvement. Want me to fix them?

Options:
- A) Fix all — upgrade every issue below 7/10
- B) Fix one at a time — walk through each
- C) Just the report — I'll fix them manually

## Error Handling

- If `gh` is not available: ask user to paste issue body, skip update step (output markdown instead)
- If issue not found: "Issue #{number} not found. Check the number and try again."
- If no write permission: generate the updated body as markdown for manual copy
- If issue is closed: warn "This issue is closed. Review anyway?" (still useful for learning)
- If issue body is empty: score 0/10, offer to generate from title only
