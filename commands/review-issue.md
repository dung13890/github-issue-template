# Review GitHub Issue for AI-Readiness

Review this GitHub Issue for AI-readiness: $ARGUMENTS

## Instructions

1. **Fetch the issue.** If a number was given (e.g., `42` or `#42`), run `gh issue view NUMBER --json title,body,labels,state`. If a URL was given, extract the number. If nothing was given, run `gh issue list --state open --limit 10` and ask which to review.

2. **Detect type and size** from the issue content:
   - Bugfix (S) | Feature (M/L) | Epic (XL)

3. **Score each field** using this rubric:

   | Score | Meaning |
   |-------|---------|
   | ✓ (2) | Present, clear, specific, actionable |
   | △ (1) | Present but vague, incomplete, or missing priority markers |
   | ✗ (0) | Missing entirely |

   **Fields to score (by size):**

   | Field | S | M/L | XL |
   |-------|---|-----|-----|
   | Intent | ✓ | ✓ | ✓ |
   | Why | — | ✓ | ✓ |
   | Acceptance Criteria | ✓ | ✓ | ✓ |
   | Scope Boundary | — | ✓ | ✓ |
   | Reference Files | ✓ | ✓ | ✓ |
   | Dependencies | — | ✓ | ✓ |
   | Size Estimate | — | ✓ | ✓ |
   | Architecture | — | — | ✓ |

   **AC scoring detail:**
   - ✓ = checkboxes with MUST/SHOULD, each testable
   - △ = has items but no priority, or items are vague
   - ✗ = no acceptance criteria

4. **Present the scorecard:**

   ```
   ISSUE REVIEW: #NUMBER — "Title"
   Type: {type} | Size: {size}
   ════════════════════════════════════════
   Intent:          {✓/△/✗}  {explanation}
   Why:             {✓/△/✗}  {explanation}
   Acceptance:      {✓/△/✗}  {explanation}
   Scope Boundary:  {✓/△/✗}  {explanation}
   Reference Files: {✓/△/✗}  {explanation}
   Dependencies:    {✓/△/✗}  {explanation}
   Size Estimate:   {✓/△/✗}  {explanation}
   Architecture:    {✓/△/✗}  {explanation}
   ════════════════════════════════════════
   AI-READY SCORE: X/10
   Missing: {list}
   Weak: {list}
   ```

5. **If score < 8/10, offer to fix:**
   - Read CLAUDE.md for project conventions
   - Search the codebase for relevant Reference Files
   - Generate missing fields (Why, Scope Boundary, AC with MUST/SHOULD, etc.)
   - Show the proposed additions to the user
   - If approved, update via `gh issue edit NUMBER --body "NEW_BODY"`

6. **After fixing:** Show the new score and offer to decompose into tasks.

## Batch Mode

If the user says "review all" or "review open issues":
- Fetch all open issues: `gh issue list --state open --json number,title,body --limit 30`
- Score each one
- Present a summary table with scores
- Offer to fix all issues below 7/10

## Error Handling

- No `gh` CLI: ask user to paste issue body, output fixes as markdown
- Issue not found: ask user to check the number
- No write permission: output the fixed body as markdown for manual copy
