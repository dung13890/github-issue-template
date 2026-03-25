# Example: Feature Spec (L-size)

> This is a filled-in example of the feature-spec template using a real GroupOps feature.

---

## Intent

Users can see a timeline of all actions (expense created, budget updated, member invited) within their group.

## Why

Group admins have no visibility into what members are doing. They discover problems (duplicate expenses, wrong categories) too late. They need a chronological feed to audit activity.

## Acceptance Criteria

- [ ] MUST: API endpoint returns paginated activity events for a group
- [ ] MUST: Events include: expense CRUD, budget CRUD, member join/leave
- [ ] MUST: Frontend page shows timeline with infinite scroll
- [ ] SHOULD: Events show actor name, action, target, and timestamp
- [ ] SHOULD: Filter by event type

## Scope Boundary

- NOT: real-time WebSocket updates (future)
- NOT: notifications/push alerts
- NOT: activity across groups (only within active group)

## Reference Files

- `internal/delivery/http/expense_handler.go` — handler pattern to follow
- `internal/usecase/expense_usecase.go` — usecase pattern
- `internal/adapter/postgres/expense_repository.go` — repository pattern
- `src/pages/ExpensesPage.vue` — frontend page pattern

## Dependencies

- Existing: groups, group_members, expenses, budgets tables
- Existing: GroupScope middleware, JWT auth
- Blocking: none — can start immediately

## Size Estimate

L

---

## AI-Generated Task Checklist (Layer 2)

> This is what AI generated after reading the spec in Plan Mode:

### Phase 1: Data Layer
- [ ] [DB] Create `activities` migration + Activity entity/DAO/DTO + ActivityRepository with Create() and ListByGroup()
- [ ] [Test] Verify migration + repository CRUD

### Phase 2: Business Logic
- [ ] [Backend] Create ActivityUseCase with LogActivity() and GetGroupTimeline()
- [ ] [Backend] Add activity logging to ExpenseUseCase, BudgetUseCase, GroupMemberUseCase

### Phase 3: API
- [ ] [Backend] Create ActivityHandler GET /api/v1/activities (paginated, filterable) + register route
- [ ] [Test] Handler tests for pagination, filtering, auth

### Phase 4: Frontend
- [ ] [Frontend] Create ActivityService + ActivityPage.vue with timeline + infinite scroll + route + i18n (en + vi)

### Phase 5: Polish
- [ ] [Test] Integration test: create expense -> verify activity appears
- [ ] [Frontend] Add event type filter dropdown
