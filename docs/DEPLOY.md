# Deploying the backend on a free host

The backend is one Spring Boot jar plus a MySQL database. `backend/Dockerfile` builds the image; every setting comes from environment variables.

| Variable | Meaning |
|---|---|
| `DB_URL` | `jdbc:mysql://<host>:<port>/<database>?useSSL=true&serverTimezone=UTC` |
| `DB_USER`, `DB_PASSWORD` | database login |
| `JWT_SECRET` | at least 32 random characters. Do not keep the default; anyone who knows it can forge logins. Generate one with `openssl rand -base64 48` |
| `WENS_CORS_ORIGINS` | URL of the web dashboard, e.g. `https://wens-web.example.app` |
| `WENS_TIMEZONE` | default `Africa/Cairo` |
| `WENS_FCM_CREDENTIALS` | path to the Firebase service account file (optional, see FCM_SETUP.md) |
| `PORT` | set by the host; the app listens on it |

Flyway creates the tables on the first start.

## Options

Free plans change often, so check the current limits before you choose.

1. **Container host with a free web service (for example Render) plus a free MySQL service (for example Aiven).** Create the database first and copy its host, port, user and password into `DB_URL`, `DB_USER`, `DB_PASSWORD`. Create a web service from the GitHub repo, root directory `backend`, runtime Docker, and add the variables. Free web services usually sleep after some idle minutes, so the first request after a pause takes about a minute. That is fine for a demo; the reminders on the phone do not depend on the server, but missed-dose alerts and appointment reminders only run while the server is awake. Wake it before the demo.
2. **A free virtual machine (for example Oracle Cloud Always Free).** Install Docker, then run the database and the app with `docker compose` on the same machine. It does not sleep, but setup takes longer and needs a card for sign-up.
3. **Your own laptop through a tunnel** (for example Cloudflare Tunnel or ngrok) for the discussion day only: `docker compose up -d`, `mvn spring-boot:run`, then expose port 8080.

## Check it works

```
curl https://<your-host>/api/health        # {"status":"UP"}
```

Open `https://<your-host>/swagger-ui.html` for the API. Then point the apps at it:

- mobile: `flutter run --release --dart-define=API_BASE_URL=https://<your-host>`
- web: `VITE_API_URL=https://<your-host> npm run build`, then host `web/dist` on any static host (the SPA needs every path to fall back to `index.html`). Set `WENS_CORS_ORIGINS` on the backend to the dashboard URL.

The release build of the mobile app uses HTTPS only; the plain HTTP exception exists only in debug builds.
