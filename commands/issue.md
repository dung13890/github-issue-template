# Generate AI-Optimized GitHub Issue

Generate a complete, AI-ready GitHub Issue from this description: $ARGUMENTS

## Instructions

1. **Read context:** Read CLAUDE.md and TODOS.md if they exist. Check `gh issue list --state open --limit 10` for duplicates.

2. **Detect type and size** from the description:
   - Bugfix (S): broken behavior, < 3 files
   - Feature (M/L): new capability, 3-15 files
   - Epic (XL): multi-system change, 15+ files

3. **Find Reference Files** by searching the codebase for patterns relevant to this issue. Use grep/glob to find similar handlers, pages, services, or models. Pick the 2-4 most relevant files.

4. **Generate the issue body** based on detected size:

   **S (bugfix):** Intent + Acceptance Criteria (MUST/SHOULD) + Reference Files

   **M/L (feature):**
   - **Intent:** One sentence — what should exist after this is done
   - **Why:** Who has the problem, what pain it causes
   - **Acceptance Criteria:** 3-6 checkboxes with MUST/SHOULD priority
   - **Scope Boundary:** 2-3 things explicitly NOT in scope
   - **Reference Files:** 2-4 specific files to follow as patterns
   - **Dependencies:** What already exists, what blocks this
   - **Size Estimate:** M or L

   **XL (epic):** All M/L fields plus Architecture section (bounded contexts, new data models, data flow diagram)

5. **Show the generated issue** to the user with a proposed title. Ask if they want to:
   - Create it via `gh issue create`
   - Edit it first
   - Just get the markdown

6. **After creation (M/L/XL only):** Offer to decompose into tasks using Plan Mode.

## Quality Rules

- Acceptance Criteria: every item must be independently testable
- Scope Boundary: always include — prevents AI from over-building
- Reference Files: point to SPECIFIC files, not general areas
- Check TODOS.md for duplicates or related items before generating
- If `gh` is not available, output markdown for manual copy
