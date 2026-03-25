# Example: Task Spec / Epic (XL-size)

> This is a filled-in example of the task-spec template using a real GroupOps feature.

---

## Intent

Groups can track money coming in (contributions from members) alongside expenses going out, with a visible balance.

## Why

Groups need to see the full financial picture: contributed X, spent Y, balance Z. Currently only expenses are tracked — there's no way to know how much money the group has.

## Acceptance Criteria

- [ ] MUST: Members can record contributions (who paid, how much, when)
- [ ] MUST: Dashboard shows: total contributed, total spent, current balance
- [ ] MUST: Contribution history page with filtering by member and date range
- [ ] SHOULD: Admins can edit/delete contributions
- [ ] SHOULD: Activity timeline logs contribution events

## Scope Boundary

- NOT: Payment processing (Stripe, bank transfers) — contributions are manual records
- NOT: Per-member balance tracking (who owes whom) — that's a separate feature
- NOT: Budget integration (budgets track spending limits, not fund sources)

## Architecture

### Bounded Contexts
- **Funds** (new): contributions, balance calculation
- **Dashboard** (existing): add balance summary
- **Activity** (existing): log contribution events

### New Data Models
- `contributions` table: id, group_id, user_id, amount, description, date, created_at, deleted_at
- Balance is calculated (SUM contributions - SUM expenses), not stored

### Data Flow
```
Member submits contribution
  -> ContributionHandler validates + authorizes (admin/member only)
  -> ContributionUseCase.Create() persists to DB
  -> ActivityUseCase.LogActivity() records event (fire-and-forget)
  -> Dashboard cache invalidated

Dashboard request
  -> DashboardUseCase.GetSummary() queries both expenses + contributions
  -> Returns: { total_contributed, total_spent, balance }
```

## Reference Files

- `internal/delivery/http/expense_handler.go` — handler pattern
- `internal/usecase/expense_usecase.go` — usecase with activity logging
- `internal/adapter/postgres/dashboard_repository.go` — dashboard queries
- `src/pages/ExpensesPage.vue` — list page pattern with filters

## Dependencies

- Existing: groups, group_members, expenses, dashboard, activity timeline
- Blocking: none

## Size Estimate

XL

---

> **Next step:** Split into 3 L-sized issues:
> 1. Backend: contributions CRUD + migration + tests
> 2. Dashboard: balance calculation + cache integration
> 3. Frontend: contributions page + dashboard balance widget + i18n
