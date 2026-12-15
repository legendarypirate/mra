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
cd app && flutter pub get && flutter run                                   # Android emulator
```

The app reads the API address from `--dart-define=API_URL=...`. **Release builds** (`flutter build apk` / `flutter build ipa`) default to `https://mraapi.teensclub.mn`. **Debug** defaults to `http://10.0.2.2:4100` (Android emulator → host). Override either mode with `--dart-define=API_URL=...`.

```bash
# Store builds (production API is already the release default)
cd app && flutter build appbundle    # Google Play
cd app && flutter build ipa          # App Store (macOS + Xcode)

# Chrome — the port must be listed in CORS_ORIGIN in backend/.env (e.g. http://localhost:3170)
flutter run -d chrome --web-port 3170 --dart-define=API_URL=http://localhost:4100
# A real phone on the same Wi-Fi: use the computer's LAN address
flutter run --dart-define=API_URL=http://192.168.1.20:4100
```

Guests see events, sports, public notices and the member list. Member companies log in with the HR username and password the admin gives them; the token is kept in secure storage and the app logs out by itself when the server rejects it.

`.env` and `.env.local` files are never committed. Only the `.env.example` files are in git.

More detail: [backend/README.md](backend/README.md), [admin/README.md](admin/README.md).

## Production

1. Back up the database.
2. `cd backend && npm run migrate`
3. First deploy only: `npm run create-admin -- <username> <password>`

**Never run `npm run seed` on production.** It adds demo companies with known passwords.
