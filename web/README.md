# Wens web (caregiver dashboard)

React 18 + TypeScript + Vite. It talks to the Spring Boot API in `../backend`. Patients use the mobile app, so this app accepts caregiver accounts only.

## Run

```bash
docker compose up -d            # MySQL (repository root)
cd backend && mvn spring-boot:run
cd web && npm install && npm run dev   # http://localhost:5173
```

The dev server forwards `/api` to `http://localhost:8080`, so no CORS setup is needed locally. For a deployed web app set `WENS_CORS_ORIGINS` on the backend to the origin of the site.

| Command | What it does |
|---|---|
| `npm run dev` | dev server |
| `npm test` | Vitest and Testing Library |
| `npm run lint` | TypeScript check |
| `npm run build` | production build in `dist/` |

## Screens (Sprint 1 and 2 API)

| Route | Content | Endpoints |
|---|---|---|
| `/login`, `/register` | sign in, create caregiver account | `POST /api/auth/login`, `/register` |
| `/` | my patients, add patient | `GET, POST /api/patients` |
| `/patients/:id` | invitation code (until linked) | `POST /api/patients/{id}/invite-code` |
| tab Profile | medical profile | `GET, PUT /api/patients/{id}/profile` |
| tab Emergency contacts | list, add (max 5), delete | `/api/patients/{id}/contacts` |
| tab Medicines | medicines with times | `/api/patients/{id}/medications`, `/api/medications/{id}`, `/api/schedules/{id}` |
| tab Today | doses of a day with status | `GET /api/patients/{id}/doses?date=` |

English and Arabic (RTL) are switched from the top bar. The alerts inbox and appointments pages are added after Sprint 3 is merged.

## Structure

```
src/api        fetch client, types, one function per endpoint
src/auth       session (token in localStorage), unauthorized handler
src/pages      screens
src/components shared form and state helpers
src/i18n.tsx   en and ar texts, direction
src/__tests__  Vitest tests
```
