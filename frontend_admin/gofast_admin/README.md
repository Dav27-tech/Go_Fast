# GOFAST Admin

The admin frontend is a React 19 + TypeScript application built with Vite 8.
It uses React Router for client-side routes and the existing global CSS
approach; no component library or CSS framework is required.

## Development

Requirements: Node.js and npm.

```powershell
npm ci
Copy-Item .env.example .env.local
npm run dev
```

Vite serves the frontend on its local development URL. The development server
proxies `/v1` requests to `http://localhost:3000`, avoiding browser CORS
requests. Set `VITE_API_PROXY_TARGET` in `.env.local` if the backend is hosted
elsewhere. `VITE_API_BASE_URL` is the same-origin API prefix used by the
frontend and defaults to `/v1`.

The development server proxies `/v1` and `/health` to the backend. Production
hosting must provide those same-origin routes itself.

## Project foundation

```text
public/
  gofast-logo.png     Official GOFAST logo and favicon
src/
  assets/
  components/layout/  Admin shell and responsive navigation
  components/ui/      Shared tables, filters, forms, badges, and empty states
  config/             Validated frontend environment configuration
  features/auth/      Email/password admin login, in-memory auth context, and route guard
  features/dashboard/ Overview page and future-ready metric cards
  features/users/     Passenger management placeholder
  features/drivers/   Driver list and document-review placeholders
  features/vehicles/  Vehicle management placeholder
  features/trips/     Trip management placeholder
  features/fares/     Pricing configuration placeholder
  features/payments/  Payment monitoring placeholder
  features/reports/   Reporting placeholder
  features/settings/  Authenticated account and platform settings
  routes/             React Router setup
  services/           Shared HTTP API client
  index.css           Global styles and design tokens
```

Admin routes are `/` (overview), `/users`, `/drivers`, `/vehicles`, `/trips`,
`/fares`, `/payments`, `/reports`, and `/settings`. All are behind the admin
role guard.

The shared API client throws `ApiError` with the backend message, status, and
error code when available, and reports network failures explicitly. Authentication
uses admin email/password login, refresh, and profile endpoints. Administrator
routes require an `admin` role; the role is checked both in the login response
and by fetching the authenticated profile.

Access and refresh tokens exist in memory only. Reloading or closing the tab
clears the session and requires logging in again; this avoids persistent
browser-readable tokens because the backend currently returns tokens in JSON
instead of secure HttpOnly cookies. Logout clears frontend tokens, but the API
does not currently document a logout/revocation endpoint, so a refresh token
already issued remains valid server-side until rotation or expiry.

The backend seeds a development admin account from `ADMIN_EMAIL` and
`ADMIN_PASSWORD` in the backend environment. Run `npm run db:seed` in the API
container to create/update that account. Change the development defaults
before any shared or deployed environment. Local defaults are
`admin@gofast.dev` and `GofastAdminDev123!`; the login screen sends these
credentials to `POST /v1/auth/admin/login`.
The backend currently documents profile retrieval and updates (`fullName`,
`language`) but no administrative passenger, driver, trip, or payment APIs.
The relevant management pages therefore expose empty states and disabled
controls rather than simulated records or operations.
Global CSS variables define the shared color, type, spacing, radius, and shadow
scales.

## Commands

```powershell
npm run dev
npm run build
npm run lint
npm run preview
```
