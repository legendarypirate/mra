# MRA Connect — Монголын авто замчдын холбоо

Mobile app, API and admin panel for the association's member companies, events, dues and sports.

| App | Path | Port | Stack |
|---|---|---|---|
| Mobile app | `app/` | – | Flutter |
| API | `backend/` | 4100 | Express + Sequelize + PostgreSQL |
| Admin | `admin/` | 3160 | Next.js |

## Setup

You need Node.js 20+, PostgreSQL and Flutter.

```bash
# 1. Database
createdb mra

# 2. API — fill in DB_PASS and JWT_SECRET in backend/.env
cp backend/.env.example backend/.env
cd backend && npm install && npm run migrate && npm run seed && npm run dev   # http://localhost:4100

# 3. Admin (new terminal, from the repo root)
cd admin && cp .env.example .env.local && npm install && npm run dev        # http://localhost:3160

# 4. Mobile app (new terminal, from the repo root)
cd app && flutter pub get && flutter run
```

`.env` and `.env.local` files are never committed. Only the `.env.example` files are in git.

More detail: [backend/README.md](backend/README.md), [admin/README.md](admin/README.md).

## Production

1. Back up the database.
2. `cd backend && npm run migrate`
3. First deploy only: `npm run create-admin -- <username> <password>`

**Never run `npm run seed` on production.** It adds demo companies with known passwords.
