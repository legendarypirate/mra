# MRA Connect — Admin

Admin panel for the backend in `../backend`. Next.js 16 (App Router, TypeScript), Tailwind CSS 4, shadcn/ui (Radix), lucide-react, sonner, date-fns. The interface is in Mongolian.

## Setup

Start the backend first (see `../backend/README.md`), then:

```bash
cd admin
npm install
cp .env.example .env.local
npm run dev        # http://localhost:3160
```

Log in with the superadmin made by the backend seed (`admin` / `SEED_ADMIN_PASSWORD`).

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

| Path | Page |
|---|---|
| `/login` | Нэвтрэх |
| `/dashboard` | Хянах самбар — totals, quick approve and reject (with confirmation) |
| `/companies`, `/companies/:id` | Гишүүн компаниуд — edit, reset password, dues by year |
| `/dues` | Гишүүнчлэлийн татвар — check receipts; the amount is entered or confirmed when approving |
| `/events` | Арга хэмжээ — table or cards, image upload |
| `/registrations` | Бүртгэлүүд — details, edit team and players, approve, reject, CSV |
| `/notices` | Мэдэгдэл |
| `/sports` | Спорт — info and match scores |
| `/admins` | Админууд — superadmin only |

Every admin can change their own password from the name menu in the top bar («Нууц үг солих»).

## Code

- `src/lib/api.ts` — requests to the backend. A `401` logs the admin out.
- `src/lib/auth.ts` — login token in localStorage, current admin.
- `src/lib/labels.ts` — Mongolian labels and badge colors, same as `app/lib/models.dart`.
- `src/lib/hooks.ts` — `useFetch`, `run` (action + toast), `useQuery` (filters in the URL).
- `src/components/shell.tsx` — menu, top bar, login check.
- `src/components/data-table.tsx` — table on wide screens, cards on phones.
- `src/components/form-drawer.tsx` — every create/edit form, built from a list of fields.
- `src/components/confirm.tsx` — confirm dialog.
- `src/app/globals.css` — brand colors for light and dark mode.

The login check here only controls what is shown. The backend checks every request.
Cache Components is off in `next.config.ts` because all data is loaded in the browser.
