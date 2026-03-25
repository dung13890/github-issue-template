---
name: Feature Spec
description: Plan a new feature or enhancement (M/L-size — AI decomposes into tasks)
labels: ["feature"]
---

## Intent
<!-- ONE sentence: what should exist after this is done that doesn't exist now? -->


## Why
<!-- What problem does this solve? Who feels the pain? What happens if we don't do this? -->


## Acceptance Criteria
<!-- Checkboxes. Each one is testable. Use MUST vs SHOULD to signal priority. -->
- [ ] MUST:
- [ ] MUST:
- [ ] SHOULD:

## Scope Boundary
<!-- What is explicitly OUT of scope? This prevents AI from over-building. -->
- NOT:
- NOT:

## Reference Files
<!-- 1-3 files AI should follow as patterns for this feature.
     Point to your best, most recent implementations. -->


## Dependencies
<!-- What must exist before this can start? What's already built? -->
- Existing:
- Blocking:

## Size Estimate
<!-- M (3-8 files) | L (8-15 files) -->


<!--
AI DECOMPOSITION PROMPT (use in Claude Code Plan Mode — Shift+Tab):

Read this feature spec. Generate an ordered task checklist where each task:
1. Represents one logical change (however many files the architecture requires)
2. Is verifiable before proceeding (test or manual check)
3. Is listed in dependency order
4. Is tagged with layer: [DB] [Backend] [Frontend] [Test]

Follow-ups to try:
- "Merge these tasks — they're one logical change"
- "Add a verification task to this phase"
- "Can frontend start with mock data while backend is built?"
-->
