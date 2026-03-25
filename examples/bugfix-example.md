# Example: Bugfix (S-size)

> This is a filled-in example of the bugfix template using a real GroupOps issue.

---

## Intent

Currency formatting on the dashboard shows "50000" instead of "50,000 ₫" for Vietnamese locale.

## Acceptance Criteria

- [ ] MUST: Dashboard amounts display with thousand separators and ₫ symbol
- [ ] MUST: Works for both en and vi locales
- [ ] SHOULD: CurrencyInput component also uses the same formatter

## Reference Files

- `src/composables/useFormat.ts` — existing formatting utilities
- `src/components/ui/CurrencyInput.vue` — the component that likely has the bug
- Check `Intl.NumberFormat` locale settings
