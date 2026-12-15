# MRA Connect — Admin

Admin panel for the backend in `../backend`. Next.js 16 (App Router, TypeScript) and Tailwind CSS 4 (without its preflight reset). The interface is in Mongolian.

The design, wording and validation follow `reference/MRA_Web_Admin_v12.html` (admin part only). Everything is read from and saved to the backend; nothing is kept in localStorage except the login token.

## Setup

Start the backend first (see `../backend/README.md`), then:

```bash
cd admin
npm install
cp .env.example .env.local
npm run dev        # http://localhost:3160
```

Log in with the superadmin made by the backend seed (`ADMIN_USERNAME` / `ADMIN_PASSWORD`) or by `npm run create-admin`.

| Name | Meaning | Default |
|---|---|---|
| `NEXT_PUBLIC_API_URL` | Backend address. It is built into the code, so run `npm run build` again after changing it. | `http://localhost:4100` |

| Command | What it does |
|---|---|
| `npm run dev` | Development server on port 3160 |
| `npm run build` | Production build, including the TypeScript check |
| `npm start` | Runs the production build on port 3160 |
| `npm run lint` | ESLint |

## Pages

| Path | Page | In the reference HTML |
|---|---|---|
| `/privacy` | Нууцлалын бодлого (нийтийн, аппын дэлгүүрт заах URL) | — |
| `/login` | Удирдлагын систем | `renderAdminLogin()` |
| `/dashboard` | Ерөнхий самбар | `adminOverview()`, `adminStats()` |
| `/events` | Арга хэмжээ | `adminEventTable()` |
| `/sports` | Спорт / тоглолт | `adminSports()` |
| `/registrations` | Бүртгэлүүд | `adminRegistrations()` |
| `/fees` | Жилийн гишүүний татвар | `adminFees()` |
| `/companies` | Компани / HR | `adminCompanies()` |
| `/notices` | Мэдээ, мэдэгдэл | `adminNotices()` |
| `/reports` | Тайлан / өгөгдөл | `adminReports()` |

The selected dues year (2025–2028, starts at 2027 as in the HTML) is shared by the dashboard, companies, fees and reports pages.

## Code

- `src/app/mra.css` — the reference HTML's CSS, copied unchanged (admin rules only). Change the look here.
- `src/components/icon-sprite.ts`, `icon.tsx` — the HTML's `#i-*` SVG icons and `icon()`.
- `src/components/shell.tsx` — sidebar (with the pending-registration badge), top bar, phone menu, logout, login check.
- `src/components/admin-context.tsx` — selected dues year and the open modal.
- `src/components/modals.tsx` — every form from `renderModal()` / `onSubmit()`, with the same checks and toast messages.
- `src/lib/api.ts` — requests to the backend. A `401` logs the admin out.
- `src/lib/hooks.ts` — `useFetch` / `useFetchAll` (loading and error state), `run` (change + reload + toast).
- `src/lib/mra.ts` — labels, money and dues date rules from the HTML.
- `src/lib/toast.tsx` — the HTML's single toast.

The login check here only controls what is shown. The backend checks every request.

## Differences from the reference HTML

- Rejecting a registration asks for a reason: the backend requires one (`adminNote`).
- Editing a company leaves «HR нууц код» empty; the server never returns passwords. Filling it in sets a new one (at least 8 characters on the server).
- The demo login hint (`mra.admin / admin2026`) and «Демо өгөгдлийг анхны байдалд оруулах» are left out.
- Demo wording changed to match the real backend: «Систем идэвхтэй», «Нэг мэдээллийн сан», no demo-caution notes in the company and sport forms, the password hint says «8-аас дээш тэмдэгт», and deleting an event warns that events with registrations can't be deleted.
- JSON backup and restore use the server's backup format and need a superadmin.
- TODO: the «Аппын шууд харагдац» live phone preview.
