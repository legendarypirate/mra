# MRA Connect — Backend

Express 5 + Sequelize 6 + PostgreSQL API for the MRA Connect app.

## Setup

You need Node.js 20+ and PostgreSQL.

```bash
cd backend
npm install
cp .env.example .env     # then fill in DB_USER, DB_PASS, JWT_SECRET and ADMIN_PASSWORD
createdb mra             # skip if it already exists
npm run migrate          # creates the tables
npm run seed             # local only: adds demo data
npm run dev              # http://localhost:4100
```

After pulling new code, run `npm run migrate` before starting the server, so new columns exist. `migrate` also renames old notice audience values (`hr` → `members`).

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
| `ADMIN_USERNAME` | Superadmin that `npm run seed` creates | `admin` |
| `ADMIN_PASSWORD` | Its password (8–72 characters), stored as a bcrypt hash. **Required for seed.** If that admin already exists, seed leaves its password alone. (`SEED_ADMIN_PASSWORD` is still read as an old name for it.) | none |

## Scripts

| Command | What it does |
|---|---|
| `npm run dev` | Starts the server and restarts it on file changes |
| `npm start` | Starts the server |
| `npm run migrate` | Updates the table structure only (`sequelize.sync({ alter: true })`). Adds no data. Safe to run again |
| `npm run create-admin -- <username> <password> ["Name"]` | Adds one superadmin. For production instead of `seed` |
| `npm run seed` | Adds demo data, only if **every** table is empty. Otherwise it changes nothing. Does not touch the table structure |
| `npm run seed -- --force` | Adds missing demo rows even if there is data. Never overwrites or deletes rows, but deleted demo rows come back. The extra `--` is required |

The seed creates the superadmin from `ADMIN_USERNAME` / `ADMIN_PASSWORD` and the 20 demo companies from `seedCompanies` in the reference admin HTML, whose password is `123456` (stored hashed).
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
| POST | `/login` or `/auth/login` | `{ username, password }` → `{ token, admin }`. Both share one rate limit |
| GET | `/auth/me` | Current admin |
| PUT | `/me/password` | `{ currentPassword, newPassword }`, returns a new `token`; use it, because the old one stops working. A wrong current password returns `400`, not `401` |
| GET | `/dashboard` | `?year=` (default: this calendar year) → `companies, events, openEvents, pendingRegistrations, pendingReceipts, paidCount, duesCollected, unpaid: [{ companyId, name, amount, dueDate }]` |
| GET, POST | `/companies` | `?active=true\|false` |
| GET | `/companies/export` | CSV with that year's dues. `?year=` (default `SEASON_YEAR`), `?q=`, `?active=` |
| GET, PUT, DELETE | `/companies/:id` | Cannot delete one with registrations or dues; deactivate it instead |
| POST | `/companies/:id/reset-password` | `{ password }` |
| GET, PUT | `/companies/:id/dues/:year` | `{ amount, status, reference, paidDate, dueDate }`. `paid` needs an amount above 0 and a `paidDate`; `dueDate` is then set to `paidDate` + 1 year (day clamped to the month's end), whatever is sent |
| GET | `/dues` | `?year=&status=`. With a year, companies without a record appear as `unset` with the 2,500,000 ₮ fee |
| GET | `/dues/export` | CSV. `?year=` (default `SEASON_YEAR`), `?status=`, `?q=` |
| POST | `/dues/:id/approve`, `/dues/:id/reject` | `pending` → `paid` / `unpaid`. Approve takes `{ amount? }` and is refused if the amount is still 0 |
| GET, POST | `/events` | `?category=&status=`. `theme` and `emoji` are set from `category` + `kind` (as in the reference HTML) and can't be sent. `summary` defaults to `subtitle` |
| GET, PUT, DELETE | `/events/:id` | Cannot delete one with registrations |
| POST, DELETE | `/events/:id/image` | Form field `image`; JPG, PNG or WEBP up to 5 MB |
| GET, POST | `/registrations` | `?eventId=&companyId=&status=&sportKind=`. POST skips open/closed and dues rules, but not duplicates |
| GET | `/registrations/export` | CSV, same filters |
| GET, PUT, DELETE | `/registrations/:id` | PUT takes any of `teamName, gender, captain, phone, note, players, adminNote`, in any status, with the same validation and duplicate rules as create |
| POST | `/registrations/:id/approve` | `{ adminNote? }` |
| POST | `/registrations/:id/reject` | `{ adminNote }` required |
| GET, POST | `/notices` | `?audience=public|members&published=` |
| GET, PUT, DELETE | `/notices/:id` | |
| GET, PUT | `/sports/:kind/info?year=` | |
| GET, POST | `/sports/:kind/matches?year=` | `{ stage, zone, teamARegId, teamBRegId, scoreA, scoreB, when }`. Both teams must be different, **approved** registrations of that sport and year; scores ≥ 0. `teamA`/`teamB` names are filled in from the registrations |
| GET, PUT, DELETE | `/sports/:kind/matches/:id` | A registration used in a match can't be deleted (`409`) |
| GET, POST | `/admins` | Superadmin only |
| GET, PUT, DELETE | `/admins/:id` | Superadmin only |
| GET | `/backup` | Superadmin only. JSON of every table except admins, including company password hashes — keep it safe |
| POST | `/backup/import` | Superadmin only. Body: a file from `GET /backup` (up to 50 MB). **Replaces** all companies, dues, events, notices, registrations, sport info and matches in one transaction; admins are untouched. All rows are checked first, so a bad file changes nothing. Logs out every HR session. Uploaded images are not in the backup |

`:kind` is `billiards`, `darts`, `basketball` or `volleyball`.

## App endpoints — `/api/app`

| Method | Path | Login | Notes |
|---|---|---|---|
| POST | `/auth/login` | – | → `{ token, company }` |
| GET | `/events` | – | `?category=&q=` |
| GET | `/events/:id` | – | Number, or the app's old id such as `ev-sports` |
| GET | `/notices` | optional | `members` notices appear only with a company token |
| GET | `/sports/:kind` | – | `?year=` → `{ kind, year, seasonYear, info, matches }` |
| GET | `/companies` | – | `?q=` → active member companies, `{ id, name }` only |
| GET | `/me` | HR | `{ company, seasonYear, dues }`. Dues always include `SEASON_YEAR` − 1, `SEASON_YEAR` and + 1; years without a record come back as `unset` with the 2,500,000 ₮ fee and `id: null` |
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
