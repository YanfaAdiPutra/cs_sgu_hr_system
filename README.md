# Nusantara Corp HR & Attendance System

> **SGU CS Workshop**
>
> This is a fully working HR system. Your job is to explore the codebase,
> understand how it is built, and propose improvements — not to fix the code.

---

## Tech Stack

| Layer    | Technology                  | Notes                                |
| -------- | --------------------------- | ------------------------------------ |
| Backend  | **Serverpod 2.x** (Dart)    | Type-safe RPC, auto-generated client |
| Database | **PostgreSQL 16**           |                                      |
| Cache    | **Redis 7**                 | Serverpod session store              |
| Frontend | **Flutter Web**             | Single-page app, served by nginx     |
| Runtime  | **Docker / docker-compose** | One command starts everything        |

---

## Quick Start

### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) — that's all.
- No Dart, Flutter, PostgreSQL, or Node.js needed on your machine.

### Run

```bash
# Clone the project
git clone https://github.com/YanfaAdiPutra/cs_sgu_hr_system.git
cd cs_sgu_hr_system

# Make the start script executable (first time only)
chmod +x start.sh

# Build images and start all services
./start.sh
```

The script will:

1. Verify Docker is running
2. Check for port conflicts (3000, 8080, 5432, 6379)
3. Build all images — **first run takes 5–10 min** (compiles Dart + Flutter inside Docker)
4. Wait for each service to become healthy
5. Open `http://localhost:3000` in your browser automatically

> **Tip:** subsequent starts with `./start.sh --no-build` take under 10 seconds.

### Other commands

```bash
./start.sh --no-build   # restart without rebuilding (fast)
./start.sh --stop       # stop all containers
./start.sh --reset      # wipe the database + full rebuild from scratch
./start.sh --logs       # tail live logs from all services
./start.sh --help       # show all options
```

---

## Access

| URL                     | What you see                  |
| ----------------------- | ----------------------------- |
| `http://localhost:3000` | Flutter Web app (main entry)  |
| `http://localhost:8080` | Serverpod API (called by app) |
| `http://localhost:8081` | Serverpod Insights dashboard  |

---

## Login Credentials

All passwords: **`password123`**

| Name            | Email                    | Role     | Department           |
| --------------- | ------------------------ | -------- | -------------------- |
| Budi Santoso    | admin@nusantara.id       | Admin    | HR & General Affairs |
| Siti Rahayu     | siti.rahayu@nusantara.id | Manager  | Project Management   |
| Rendra Wijaya   | rendra@nusantara.id      | Manager  | Tech Dev             |
| Rizky Pratama   | rizky@nusantara.id       | Employee | Tech Dev             |
| Fajar Nugroho   | fajar@nusantara.id       | Employee | Tech Dev             |
| Laras Setiawati | laras@nusantara.id       | Employee | Tech Dev             |
| Anisa Permata   | anisa@nusantara.id       | Employee | Project Management   |
| Hendra Gunawan  | hendra@nusantara.id      | Employee | Project Management   |
| Yulia Safitri   | yulia@nusantara.id       | Employee | HR & General Affairs |
| Dewi Anggraini  | dewi@nusantara.id        | Employee | Creative             |
| Bagas Kurniawan | bagas@nusantara.id       | Employee | Creative             |
| Ahmad Fauzi     | ahmad@nusantara.id       | Employee | Commercial           |
| Mega Kusuma     | mega@nusantara.id        | Employee | Commercial           |
| Dimas Prasetyo  | dimas@nusantara.id       | Employee | Commercial           |
| Nurul Hidayah   | nurul@nusantara.id       | Employee | Tech Dev (Inactive)  |

- **Admin / Manager** → Full admin panel (employees, approvals, reports)
- **Employee** → Personal dashboard (attendance, leave, overtime)

---

## Features

### Employee Dashboard

| Feature                | Description                                                           |
| ---------------------- | --------------------------------------------------------------------- |
| **Check In / Out**     | One-tap attendance. Late if after 09:00. Cannot check in twice.       |
| **Attendance History** | Full personal attendance log with dates and status.                   |
| **Leave Request**      | Submit annual / sick / personal / emergency leave. Cancel if pending. |
| **Overtime Logging**   | Log overtime hours. Convert approved overtime to comp-off leave.      |

### Admin / Manager Panel

| Feature                 | Description                                                             |
| ----------------------- | ----------------------------------------------------------------------- |
| **Overview**            | Live stats: total employees, today's attendance, pending leave count.   |
| **Employee Management** | Add, edit salary/leave balance, deactivate employees.                   |
| **Leave Approvals**     | Approve or reject pending leave requests with optional comments.        |
| **Overtime Approvals**  | Approve overtime; server updates employee's overtime balance.           |
| **Monthly Report**      | Per-employee breakdown: present days, late days, absent days, OT hours. |

---

## Architecture

```
Browser
  │
  │ http://localhost:3000
  ▼
┌─────────────────────┐
│   web (nginx)       │  serves compiled Flutter Web SPA
│   port 3000         │  built from flutter_frontend/ inside Docker
└──────────┬──────────┘
           │ Flutter calls Serverpod RPC
           │ http://localhost:8080
           ▼
┌─────────────────────┐
│   server            │  Serverpod Dart binary
│   port 8080 / 8081  │  compiled from hr_server/ inside Docker
└────┬────────────────┘
     │                 │
     ▼                 ▼
┌──────────┐    ┌──────────┐
│ postgres │    │  redis   │
│ port 5432│    │ data +   │
│ seed SQL │    │ sessions │
└──────────┘    └──────────┘
```

### Repository layout

```
hr-system/
│
├── hr_server/                        ← Serverpod backend (Dart)
│   ├── bin/main.dart                     Entry point
│   ├── lib/server.dart                   Serverpod init
│   ├── lib/src/
│   │   ├── endpoints/
│   │   │   └── hr_endpoint.dart          All backend methods
│   │   └── generated/                    Auto-generated protocol code
│   ├── migrations/
│   │   └── 20260416000000/
│   │       └── migration.sql             PostgreSQL schema + seed data
│   ├── config/
│   │   ├── development.yaml
│   │   ├── production.yaml
│   │   └── passwords.yaml
│   └── Dockerfile
│
├── hr_client/                        ← Serverpod generated client (Dart package)
│   └── lib/src/protocol/
│       ├── client.dart
│       └── protocol.dart
│
├── flutter_frontend/                 ← Flutter Web app
│   └── lib/
│       ├── main.dart
│       ├── constants.dart
│       └── screens/
│           ├── login_screen.dart
│           ├── register_screen.dart
│           ├── dashboard_screen.dart
│           └── admin_screen.dart
│
├── docker/
│   ├── Dockerfile.web                    Multi-stage: Flutter build → nginx
│   └── nginx.conf
│
├── docker-compose.yml
├── start.sh
├── CHALLENGE.md                      ← Start here
└── README.md
```

---

## Serverpod Primer

> _New to Serverpod? Read this before exploring the code._

**What is Serverpod?**
Serverpod is a Dart full-stack framework. You define `Endpoint` classes on the server.
Running `dart run serverpod_cli generate` produces matching Dart client code automatically.
The Flutter app imports that client and calls server methods like regular Dart functions —
no REST URL strings, no `jsonDecode`, no `http` package.

**How authentication works in Serverpod**

```dart
// An endpoint can require a valid session before any method runs:
@override
bool get requireLogin => true;
```

**Why `unsafeQuery()` exists**

Serverpod has a built-in ORM that generates parameterised queries. The `session.db.unsafeQuery()`
method bypasses the ORM and executes raw SQL strings. It exists for cases where you need
complex queries the ORM cannot express — but it places full responsibility on the developer
to prevent injection.

---

## Database Schema

### `employees`

| Column             | Type            |
| ------------------ | --------------- |
| `id`               | `TEXT`          |
| `name`             | `VARCHAR(100)`  |
| `email`            | `VARCHAR(100)`  |
| `password_hash`    | `VARCHAR(255)`  |
| `department`       | `VARCHAR(100)`  |
| `role`             | `TEXT`          |
| `phone`            | `VARCHAR(20)`   |
| `address`          | `TEXT`          |
| `salary`           | `NUMERIC(15,2)` |
| `leave_balance`    | `INT`           |
| `overtime_balance` | `NUMERIC(5,2)`  |
| `join_date`        | `TIMESTAMPTZ`   |
| `is_active`        | `BOOLEAN`       |

### `attendance`

| Column        | Type           |
| ------------- | -------------- |
| `id`          | `TEXT`         |
| `employee_id` | `TEXT`         |
| `date`        | `DATE`         |
| `check_in`    | `TIMESTAMPTZ`  |
| `check_out`   | `TIMESTAMPTZ`  |
| `status`      | `TEXT`         |
| `work_hours`  | `NUMERIC(5,2)` |
| `notes`       | `TEXT`         |

### `leaves`

| Column          | Type           |
| --------------- | -------------- |
| `id`            | `TEXT`         |
| `employee_id`   | `TEXT`         |
| `employee_name` | `VARCHAR(100)` |
| `start_date`    | `DATE`         |
| `end_date`      | `DATE`         |
| `type`          | `VARCHAR(50)`  |
| `reason`        | `TEXT`         |
| `days`          | `INT`          |
| `status`        | `TEXT`         |
| `requested_at`  | `TIMESTAMPTZ`  |
| `approved_by`   | `TEXT`         |
| `approved_at`   | `TIMESTAMPTZ`  |
| `comments`      | `TEXT`         |

### `overtime`

| Column          | Type           |
| --------------- | -------------- |
| `id`            | `TEXT`         |
| `employee_id`   | `TEXT`         |
| `employee_name` | `VARCHAR(100)` |
| `date`          | `DATE`         |
| `hours`         | `NUMERIC(4,2)` |
| `reason`        | `TEXT`         |
| `status`        | `TEXT`         |
| `approved_by`   | `TEXT`         |
| `approved_at`   | `TIMESTAMPTZ`  |
| `comments`      | `TEXT`         |
| `comp_off_used` | `BOOLEAN`      |
| `created_at`    | `TIMESTAMPTZ`  |

---

## Troubleshooting

### Server starts but the app can't connect

```bash
docker compose logs -f server
# Look for: "Serverpod server started on port 8080"
```

### Port already in use

Edit `docker-compose.yml` and change the **left** side of the port mapping:

```yaml
ports:
  - "3001:80" # web — now on localhost:3001
  - "8082:8080" # server — now on localhost:8082
```

Then update `flutter_frontend/lib/main.dart`:

```dart
client = Client('http://localhost:8082/');
```

Rebuild: `./start.sh`

### Reset everything to seed data

```bash
./start.sh --reset
```

Wipes all database volumes and rebuilds from scratch. Seed employees are restored automatically.

### Connect to the database directly

```bash
docker compose exec postgres psql -U serveruser -d hr_system

\dt                                     -- list all tables
SELECT name, email, role FROM employees;
SELECT * FROM attendance ORDER BY date DESC LIMIT 20;
```

### Tail logs per service

```bash
docker compose logs -f server    # Serverpod API
docker compose logs -f postgres  # PostgreSQL
docker compose logs -f web       # nginx
docker compose logs -f redis     # Redis
```

### Regenerate Serverpod client code

Only needed if you modify YAML models or add endpoint methods:

```bash
cd hr_server
dart pub get
dart run serverpod_cli generate
```

---

_SGU CS Workshop — Nusantara Corp HR System_
