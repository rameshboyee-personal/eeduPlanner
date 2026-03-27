# Pending Tasks — EeduPlanner

This file lists prioritized pending tasks to complete the EeduPlanner app (daily expenses, task management, and marriage `eedulu` features). Use this as a living checklist while developing in VS Code.

## High Priority
- [ ] Implement Expenses module
  - [ ] Domain models: `Expense`, `Category`, `RecurringExpense`
  - [ ] Data mapping and repository to Google Sheets (CRUD)
  - [ ] UI: Expenses list, Add/Edit Expense form, detail view
  - [ ] Charts: Monthly spending (line), Category breakdown (pie), Daily/weekly bar chart
  - [ ] Filters: date range, category, search, amount range
  - [ ] Pagination and lazy loading for large datasets

- [ ] Implement Marriage Eedulu module
  - [ ] Define `EeduluItem` entity and fields (item, cost, vendor, date, notes, status)
  - [ ] CRUD wired to Google Sheets (separate sheet/tab)
  - [ ] UI flows: planning checklist, budget tracker, vendor list, RSVP/guest counts
  - [ ] Charts: Budget vs Actual (bar/area), Remaining budget (gauge or donut), Expense timeline
  - [ ] Add ability to export/import CSV for vendors/guests

- [ ] Integrate Expenses + Tasks cross-links
  - [ ] Link expenses to tasks/eedulu items
  - [ ] Audit trail per item (createdBy, createdAt, updatedAt)

- [ ] Improve Google Sheets Apps Script
  - [ ] Add support for query parameters: `q`, `status`, `from`, `to`, `category`
  - [ ] Implement pagination server-side (limit/offset)
  - [ ] Ensure endpoints: `list`, `create`, `update`, `delete`, `export`
  - [ ] Add basic authentication or token validation if needed

## Medium Priority
- [ ] Full localization (l10n)
  - [ ] Generate `AppLocalizations` via `flutter gen-l10n`
  - [ ] Add another language (e.g., Telugu / Hindi) for `eedulu` users

- [ ] UX & Animations
  - [ ] Add skeleton-to-content transitions for lists
  - [ ] Animated add/remove for list items
  - [ ] Smooth navigation transitions (Hero/fade/slide) across more screens

- [ ] Permissions & Pre-conditions
  - [ ] Basic user roles (viewer/editor) and permission checks in UI
  - [ ] Pre-condition validations before create/update operations

- [ ] Error handling & retry improvements
  - [ ] Retry UI (Retry button on transient errors)
  - [ ] Centralized logging and remote error reporting option (opt-in)

## Low Priority / Nice-to-have
- [ ] Offline-first caching (SQLite or local JSON cache)
- [ ] Background sync and conflict resolution
- [ ] Export PDF reports (budget summary, expense receipts)
- [ ] Attach photos/receipts to expenses (store link in Google Drive)
- [ ] Analytics dashboard (top spend categories, forecast)
- [ ] Unit and widget tests for critical flows
- [ ] CI/CD (GitHub Actions) for builds and tests

## Dev & Packaging
- [ ] macOS packaging and notarization guide
- [ ] Add `README.md` sections for Apps Script deployment and sheet schema
- [ ] Create sample Apps Script project template for the Sheets backend

## Misc Tasks (User requested)
- [ ] Ensure every major screen uses charts to represent data
- [ ] Add a dedicated dashboard combining tasks, expenses, and marriage planning charts
- [ ] Provide easy-to-use default templates for common marriage eedulu budgets

---

When ready, open this folder in VS Code: `/Users/dharma.jalla/Documents/EeduPlanner` and track progress using this `pendingTasks.md`.
