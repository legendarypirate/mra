# MRA Connect — Backend

Express 5 + Sequelize 6 + PostgreSQL API for the MRA Connect app.

## Setup

You need Node.js 20+ and PostgreSQL.

```bash
cd backend
npm install
cp .env.example .env     # then fill in DB_USER, DB_PASS and JWT_SECRET
createdb mra             # skip if it already exists
npm run migrate          # creates the tables
npm run seed             # local only: adds demo data
npm run dev              # http://localhost:4100
```

After pulling new code, run `npm run migrate` before starting the server, so new columns exist.

## Production

**Use only `npm run migrate`. Never run `npm run seed` on production:** on an empty database it adds demo companies with known passwords.

1. Back up the database. `migrate` makes tables match the models, so if a field was removed from a model, its column **and data** are deleted.
2. `npm run migrate`
3. First deploy only: `npm run create-admin -- <username> <password>` (see below)
4. `npm start`

`migrate` adds no rows, so a brand-new production database has no admin account. `npm run create-admin -- <username> <password> ["Name"]` adds the first superadmin (password 8–72 characters). It refuses a username that already exists.

## Environment (.env)

| Name | Meaning | Default |
|---|---|---|
| `DB_NAME` `DB_USER` `DB_PASS` `DB_HOST` `DB_PORT` | PostgreSQL connection | `mra` / `postgres` / empty / `localhost` / `5432` |
| `PORT` | API port | `4100` |
| `CORS_ORIGIN` | Web addresses allowed to call the API, comma-separated (e.g. `http://localhost:3160,https://admin.example.mn`). Empty allows every origin. | `http://localhost:3160` in `.env.example` |
| `JWT_SECRET` | Key that signs login tokens. **Required.** Keep it secret. | none |
| `TRUST_PROXY` | Number of reverse proxies (nginx etc.) in front of the server, so login limits see the real client IP. Use `0` with no proxy. | `0` |
| `SEASON_YEAR` | Year used for the dues check and sport sign-ups. Change it each season. | `2026` |
| `SEED_ADMIN_PASSWORD` | First superadmin's password | `admin123` |

## Scripts

| Command | What it does |
|---|---|
| `npm run dev` | Starts the server and restarts it on file changes |
| `npm start` | Starts the server |
| `npm run migrate` | Updates the table structure only (`sequelize.sync({ alter: true })`). Adds no data. Safe to run again |
| `npm run create-admin -- <username> <password> ["Name"]` | Adds one superadmin. For production instead of `seed` |
| `npm run seed` | Adds demo data, only if **every** table is empty. Otherwise it changes nothing. Does not touch the table structure |
| `npm run seed -- --force` | Adds missing demo rows even if there is data. Never overwrites or deletes rows, but deleted demo rows come back. The extra `--` is required |

The seed creates a superadmin `admin` (password printed once) and 20 demo companies whose password is `123456`.
**Change these passwords before going live.**

## Basics

- Send the login token as `Authorization: Bearer <token>`. Tokens last 7 days. Changing or resetting a password, or deactivating the account, cancels all of that account's earlier tokens at once (`tokenVersion`). Admin and company tokens are not interchangeable.
- Login limit (admin and company counted separately): 10 failed attempts per IP + username in 15 minutes, then `429` with a `Retry-After` header. Successful logins don't count. Counters are in memory, so they reset on restart and are not shared between server processes.
- Passwords need at least 8 characters when created, reset or changed. Logging in with an older, shorter one still works.
- Errors always look like `{ "message": "..." }`, in Mongolian.
- Admin lists accept `?page=&limit=&q=` (limit up to 100) and return `{ items, total, page, limit, pages }`. Exceptions: sport matches return `{ items }`, and notices, events etc. under `/api/app` are not paged.
- `PUT` changes only the fields you send.
- Images are served from `/uploads/...`.

## Admin endpoints — `/api/admin`

All need an admin token except login.

| Method | Path | Notes |
|---|---|---|
| POST | `/auth/login` | `{ username, password }` → `{ token, admin }` |
| GET | `/auth/me` | Current admin |
| PUT | `/me/password` | `{ currentPassword, newPassword }`, returns a new `token`; use it, because the old one stops working. A wrong current password returns `400`, not `401` |
| GET | `/dashboard` | `?year=` for dues collected (default: this calendar year) |
| GET, POST | `/companies` | `?active=true\|false` |
| GET, PUT, DELETE | `/companies/:id` | Cannot delete one with registrations or dues; deactivate it instead |
| POST | `/companies/:id/reset-password` | `{ password }` |
| GET, PUT | `/companies/:id/dues/:year` | `{ amount, status, reference, paidDate, dueDate }`. `paid` needs an amount above 0 |
| GET | `/dues` | `?year=&status=`. With a year, companies without a record appear as `unset` |
| POST | `/dues/:id/approve`, `/dues/:id/reject` | `pending` → `paid` / `unpaid`. Approve takes `{ amount? }` and is refused if the amount is still 0 |
| GET, POST | `/events` | `?category=&status=` |
| GET, PUT, DELETE | `/events/:id` | Cannot delete one with registrations |
| POST, DELETE | `/events/:id/image` | Form field `image`; JPG, PNG or WEBP up to 5 MB |
| GET, POST | `/registrations` | `?eventId=&companyId=&status=&sportKind=`. POST skips open/closed and dues rules, but not duplicates |
| GET | `/registrations/export` | CSV, same filters |
| GET, PUT, DELETE | `/registrations/:id` | PUT takes any of `teamName, gender, captain, phone, note, players, adminNote`, in any status, with the same validation and duplicate rules as create |
| POST | `/registrations/:id/approve` | `{ adminNote? }` |
| POST | `/registrations/:id/reject` | `{ adminNote }` required |
| GET, POST | `/notices` | `?audience=&published=` |
| GET, PUT, DELETE | `/notices/:id` | |
| GET, PUT | `/sports/:kind/info?year=` | |
| GET, POST | `/sports/:kind/matches?year=` | |
| GET, PUT, DELETE | `/sports/:kind/matches/:id` | |
| GET, POST | `/admins` | Superadmin only |
| GET, PUT, DELETE | `/admins/:id` | Superadmin only |

`:kind` is `billiards`, `darts`, `basketball` or `volleyball`.

## App endpoints — `/api/app`

| Method | Path | Login | Notes |
|---|---|---|---|
| POST | `/auth/login` | – | → `{ token, company }` |
| GET | `/events` | – | `?category=&q=` |
| GET | `/events/:id` | – | Number, or the app's old id such as `ev-sports` |
| GET | `/notices` | optional | HR notices appear only with a company token |
| GET | `/sports/:kind` | – | `?year=` → info + matches |
| GET | `/me` | HR | Company + dues |
| GET | `/registrations` | HR | Own registrations |
| POST | `/registrations` | HR | `{ eventId, sportKind?, teamName, gender, captain, phone, note, players }` |
| PUT | `/registrations/:id` | HR | Own and `pending` only. Send any of `teamName, gender, captain, phone, note, players`; the event and sport cannot change |
| DELETE | `/registrations/:id` | HR | Own and `pending` only |
| POST | `/dues/:year/receipt` | HR | `{ reference, paidDate: "YYYY-MM-DD" }` |

## Registration rules

Ported from `registerBlockReason()` in `app/lib/app_state.dart`:

1. The sports event accepts only basketball and volleyball, and only while that sport's status is `open`.
2. The event must be `demo-open`, `open` or `interest`.
3. If `requiresDues` is on, the company's `SEASON_YEAR` dues must be `paid`.
4. At least one named player is needed.

Rules 1–3 are checked when creating only, as in the app: a pending registration can still be edited after the event closes.

Added on the server — no duplicates, on create and edit (rejected registrations don't count):

- Sport: no second team with the same sport, category (`gender`) and team name. Several different teams are fine.
- Other events: one registration per company.
