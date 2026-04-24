# System Redesign — Workshop Challenge

> **Timeline**: 4 days
> **Deliverable**: Written design proposal (no full implementation required)

---

## Background

### Phase 1 — The original system

A junior developer built an internal HR & Attendance system under time pressure. It works —
employees can log in, check in/out, submit leave, and managers can approve — but it was
written as a web-only tool targeting desktop browsers.

### Phase 2 — The new requirements

Two new business needs arrived at the same time:

**A — Cross-platform access**
Field staff and warehouse workers do not sit at desks. Management asked:
_"Can our employees use this on their phones?"_
This is why the system was rebuilt using **Flutter** — one codebase that compiles to
web, Android, iOS, and desktop. But the migration was done in a hurry. The Flutter
frontend is still designed as if it were a desktop web app only.

**B — New features**
Two features must be added to the existing codebase:

1. **Overtime tracking** — employees log extra hours; managers approve separately from leave
2. **Department-level reporting** — managers see reports for their own department only

Both features are difficult to add cleanly because of structural problems in the current code.

### Your job

You are **not** rewriting from scratch. You are proposing a better design so that the system
can be maintained by a team, extended with new features, and used on any device. For each layer:

1. Explore the codebase and understand how it currently works
2. Identify the structural problems
3. Propose a better design
4. Explain the trade-offs of your decisions

---

## What the system does

| Feature                            | Who uses it    |
| ---------------------------------- | -------------- |
| Login / Register                   | All users      |
| Daily check-in & check-out         | Employee       |
| View attendance history            | Employee       |
| Submit leave request               | Employee       |
| Log overtime hours                 | Employee       |
| View leave & overtime balance      | Employee       |
| Approve / reject leave             | Manager, Admin |
| Approve / reject overtime          | Manager, Admin |
| Add / edit / deactivate employees  | Admin          |
| View monthly attendance report     | Admin          |
| Convert overtime to comp-off leave | Manager, Admin |

---

## Codebase structure

```
hr-system/
├── hr_server/lib/src/endpoints/hr_endpoint.dart   ← Serverpod Dart backend
├── flutter_frontend/lib/
│   ├── main.dart
│   └── screens/
│       ├── login_screen.dart
│       ├── register_screen.dart
│       ├── dashboard_screen.dart
│       └── admin_screen.dart
└── hr_server/migrations/20260416000000/migration.sql   ← PostgreSQL schema
```

Start by reading the code. Form your own view of what is and isn't working before answering
the questions below.

---

## Part 1 — Backend

Read `hr_endpoint.dart` end to end, then answer:

#### 1.1 — Layer separation

Describe the layers this backend should have. For each layer:

- What is its responsibility?
- What does it know about? What is it NOT allowed to know?
- How do layers communicate?

#### 1.2 — Authentication & authorisation

Design how the backend should verify identity and enforce role-based access.

- What should a valid session look like?
- Where should the auth check happen?
- How should admin-only operations be protected?

#### 1.3 — Data access

Look at how the current code queries the database.

- What are the risks with the current approach?
- What are the two main approaches to safe data access in a Dart/Serverpod backend?
- Which would you choose and why? Show one example.

#### 1.4 — Sensitive data

Look at what the current API returns to callers.

- What should the API return for a list view vs a profile view vs a login response?
- How do you enforce this separation in code?

#### 1.5 — Transactions

Look at how `approveLeave` modifies the database.

- What is the risk if the server crashes mid-operation?
- How would you fix it?

#### 1.6 — Report performance

Look at how `getMonthlyReport` fetches data.

- What is the performance problem with the current approach?
- Sketch a single SQL query that replaces it.

---

## Part 2 — Flutter Frontend

Read `main.dart`, `dashboard_screen.dart`, and `admin_screen.dart`, then answer:

#### 2.1 — State management

- What is wrong with how the app currently manages state?
- What approach would you choose (Riverpod, BLoC, Provider, or other)?
- Why? Show how the login flow would look with your chosen approach.

#### 2.2 — Repository / service layer

- What is wrong with how screens currently communicate with the backend?
- Design a repository layer: what classes, what methods?
- How does this make the code easier to test?

#### 2.3 — Screen decomposition

- Look at `admin_screen.dart`. What is the problem with its size and structure?
- How would you break it up? Draw a simple component tree.

#### 2.4 — Configuration management

- Look at how the server URL is currently set. What is the problem?
- How should environment-specific config be handled in a Flutter Web app?

#### 2.5 — Shared widgets

- Find UI components that are duplicated across screens.
- Where would you put shared components? What else could be extracted?

#### 2.6 — Sensitive data in storage

- Look at what gets saved to local storage after login. What is the problem?
- What should actually be stored client-side? What should be fetched fresh?

#### 2.7 — Route guards

- What happens if an employee manually navigates to `/#/admin`?
- How would you implement role-based routing? Sketch the guard logic.

#### 2.8 — Cross-platform navigation

The app was originally web-only and uses hash-based URL routing (`/#/admin`).
Now it must also run on mobile phones where there is no browser URL bar.

- What is the problem with the current routing approach on mobile?
- How would you design navigation so the same code works on both web and mobile?
- Flutter has Navigator 1.0 and Navigator 2.0 (Router API). Which would you choose and why?

#### 2.9 — Responsive layout

The current UI is designed for a desktop browser (~1200px wide). Field staff will use phones.

- What breaks on a phone-sized screen with the current design?
- How would you structure the layout layer to adapt between desktop and mobile?
- What Flutter mechanism handles this? Show a sketch.

#### 2.10 — Platform-specific storage

`SharedPreferences` is used to persist data after login. On web it uses browser `localStorage`.
On mobile it uses plain-text device storage.

- What is the security risk of storing an auth token in plain-text storage?
- What is the platform-appropriate alternative on iOS, Android, and web?
- How does the storage strategy change when the app runs on mobile vs web?

---

## Part 3 — Database Schema

Read `migration.sql`, then answer:

#### 3.1 — Index strategy

- Identify which queries will be slow as data grows, and why.
- Propose an index for each. State the query it supports, the type, and whether it is
  single-column or composite.

#### 3.2 — Denormalization

- Find columns that store a copy of data that already exists in another table.
- Is that a valid design decision? When is denormalization acceptable?
- How would you fix the query without the duplicate column?

#### 3.3 — Referential integrity

- Find foreign key relationships that are not enforced at the database level.
- Write the `ALTER TABLE` statement that adds the missing constraint.
- What `ON DELETE` behaviour would you choose and why?

#### 3.4 — Audit trail

- Find where a balance column is modified inline with no history.
- Design an audit/ledger table that records every change.
- How would "current balance" be computed from this table?

#### 3.5 — Race conditions

- Find where two concurrent requests could both succeed and produce corrupt data.
- How does a database-level constraint prevent this?
- Write the SQL to add it, and describe how the application should handle the error.

---

## Part 4 — Security & Error Handling

#### 4.1 — Security checklist

Review the full codebase and fill in this table:

| Concern                        | Current state | Your fix |
| ------------------------------ | ------------- | -------- |
| SQL injection                  |               |          |
| Password storage               |               |          |
| Sensitive data in API response |               |          |
| Sensitive data in localStorage |               |          |
| Token validation               |               |          |
| Role-based access              |               |          |
| Input validation               |               |          |

#### 4.2 — Error handling strategy

Look at how errors are handled across the different screens and endpoint methods.

- What error types does the system need to handle?
- How should each type be presented to the user?
- Where in the call stack should errors be caught?

---

## Deliverables

For each section produce **one of**:

- A written description (paragraphs or bullets)
- A diagram (ASCII or hand-drawn)
- A code sketch (5–15 lines showing structure, not a full implementation)

### Minimum required per part

| Part           | Minimum deliverable                                                                        |
| -------------- | ------------------------------------------------------------------------------------------ |
| Backend        | Layer diagram + auth design + one safe query example + transaction fix                     |
| Flutter        | State management choice with justification + repository sketch + screen decomposition      |
| Cross-platform | Navigation design for web + mobile + one platform-specific storage decision with reasoning |
| Database       | Index list + denormalization fix + audit table design                                      |
| Security       | Completed security checklist with your fixes                                               |

### Grading criteria

| Criterion                                                     | Weight |
| ------------------------------------------------------------- | ------ |
| Correctly identifies the root cause (not just symptoms)       | 30%    |
| Proposed design is implementable and addresses the root cause | 30%    |
| Trade-offs are acknowledged                                   | 20%    |
| Presentation clarity                                          | 20%    |
