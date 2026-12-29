# GOFAST

GOFAST is a ride-hailing platform for motorcycle taxis and taxis in Goma. The
backend is a TypeScript/Express modular monolith backed by PostgreSQL with
PostGIS and Redis.

## Backend development

Requirements:

- Docker Desktop on Windows/macOS, or Docker Engine with the Compose v2 plugin
  on Linux.
- Node.js 24 for local development outside Docker.

Install Docker using the official instructions at
[docs.docker.com/get-docker](https://docs.docker.com/get-docker/). Verify the
installation:

```sh
docker --version
docker compose version
```

From the repository root, copy the example environment file if you want to
customize the development configuration, then start the services:

```powershell
Copy-Item .env.example .env
docker compose up --build
```

Compose also has development-only defaults, so the copy step is optional. The
API is available at `http://localhost:3000/health` and returns:

```json
{
  "status": "ok",
  "service": "gofast-api"
}
```

Browse and try the documented API endpoints at `http://localhost:3000/api-docs`.
The machine-readable OpenAPI document is at `http://localhost:3000/api-docs.json`.

PostgreSQL is published on host port `5433` by default to avoid conflicts with
a local PostgreSQL server already using `5432`. The API still connects to the
database over Compose networking at `db:5432`. Set `POSTGRES_PORT` in `.env`
if another host port is needed.
The PostGIS image uses the Debian-based `16-3.5` tag and is pinned to
`linux/amd64`; Docker Desktop can emulate it on ARM hosts.

The API waits for PostgreSQL and Redis health checks, then verifies that it can
connect to both services before accepting requests.

Useful commands:

```sh
docker compose down
docker compose logs -f api
docker compose exec api sh
docker compose exec db psql -U gofast_user -d gofast_db
```

When `backend/package.json` or `backend/package-lock.json` changes, refresh the
Compose development dependency volume and recreate the API:

```sh
docker compose run --rm --no-deps api npm ci
docker compose up -d --build --force-recreate api
```

The API health URL (`http://localhost:3000/health`) only reports API health.
To view PostgreSQL in a browser, open `http://localhost:5050` and sign in with
`PGADMIN_DEFAULT_EMAIL` and `PGADMIN_DEFAULT_PASSWORD` from `.env` (the
development defaults are `admin@gofast.dev` and
`gofast_admin_dev_password`). In pgAdmin, register a server with:

- Host: `db`
- Port: `5432`
- Maintenance database: the configured `POSTGRES_DB` (default `gofast_db`)
- Username: the configured `POSTGRES_USER` (default `gofast_user`)
- Password: the configured `POSTGRES_PASSWORD`

Use `db:5432` from pgAdmin because it shares the Compose network. Database
clients running on the host instead use `localhost:5433` by default. These
development credentials and the pgAdmin UI are for local use only.

PostgreSQL data is stored in the named `postgres_data` volume and survives
container restarts and `docker compose down`. **`docker compose down -v` removes
the persistent volumes and permanently deletes the local database data.**
Redis is intentionally ephemeral and has no persistent volume.

The Compose defaults and `.env.example` credentials/secrets are for local
development only. Set strong, unique values through `.env` for any deployment;
production startup rejects the built-in token secrets, database password,
database URL, Redis URL, and admin credentials. Token secrets must be distinct.
If you change the database username, password, or name, keep `DATABASE_URL`
consistent. Percent-encode reserved characters in credentials embedded in that
URL.

### WhatsApp OTP delivery

The default `OTP_DELIVERY_PROVIDER=development` writes eligible OTPs to API
logs for local development. To deliver through Meta, configure the following
in the ignored local `.env` file and set `OTP_DELIVERY_PROVIDER=whatsapp`:

- `WHATSAPP_ACCESS_TOKEN`: a server-side Meta access token with
  `whatsapp_business_messaging` permission. Never put this value in
  `.env.example`, frontend code, or source control.
- `WHATSAPP_PHONE_NUMBER_ID`: the WhatsApp Business sender's Phone Number ID
  (the value supplied for GOFAST is `2408951953188963`).
- `WHATSAPP_GRAPH_API_VERSION`: Graph API version, default `v27.0`.
- `WHATSAPP_OTP_TEMPLATE_NAME`: the exact name of the approved Meta
  Authentication template, default `gofast_otp`.
- `WHATSAPP_OTP_TEMPLATE_LANGUAGE_FR` and
  `WHATSAPP_OTP_TEMPLATE_LANGUAGE_EN`: the exact locale codes approved for
  that template, defaulting to `fr` and `en_US`.

Create and get approval for a WhatsApp Authentication template with a
copy-code/URL button in each configured language. The template must accept the
OTP in its body and button; GOFAST's OTP expires after five minutes, so make
the template's stated expiry agree. Meta must have the sender number set up,
and test recipients may need to be allow-listed. The app must tell users that
they are opting in to receive GOFAST verification messages on WhatsApp and
obtain their explicit consent before making either OTP request. Both request
payloads require `"whatsappOptIn": true`; the API rejects requests that omit
it. Do not send test OTPs to people who have not opted in.

After configuring a local `.env`, recreate the API so Compose passes the new
settings:

```sh
docker compose up -d --build --force-recreate api
docker compose logs -f api
```

In WhatsApp mode, provider/network errors return HTTP 503 and the pending OTP
challenge is invalidated; request cooldown and rate-limit counters remain in
force. The OTP is never returned by the API or logged in WhatsApp mode.

## Database setup

The initial SQL migrations enable PostGIS and create `roles`, `users`, and
`driver_profiles`. Migration 004 adds optional admin email/password credentials
while keeping passenger/driver phone numbers unique. Run migrations and seed
the four roles plus the configured bootstrap administrator from the running API
container:

```sh
docker compose exec api npm run db:migrate
docker compose exec api npm run db:seed
```

Check the created tables and applied migrations from the repository root:

```sh
docker compose exec db psql -U gofast_user -d gofast_db
```

At the `psql` prompt, run:

```sql
\dt
SELECT id, applied_at FROM schema_migrations ORDER BY id;
SELECT name FROM roles ORDER BY name;
SELECT extname FROM pg_extension WHERE extname = 'postgis';
```

Type `\q` to exit `psql`. If you changed the configured database username or
name, use those values in the `psql` command. A desktop PostgreSQL client such
as DBeaver can connect to `localhost:5433` with the same credentials.

Migrations are ordered SQL files and recorded in `schema_migrations`. Applying
them again is safe. `npm run db:rollback` reverts the latest migration;
`npm run db:rollback:all` reverts every migration and drops the identity tables
and PostGIS extension. Rollbacks are explicit and destructive to data in the
affected tables; ordinary forward migrations do not remove user data.

Run the database integration tests against the Compose PostgreSQL service with:

```sh
docker compose exec api npm run test:db
```

The tests create and drop a uniquely named temporary database, so the configured
PostgreSQL user needs `CREATEDB` permission (the Compose development user has
it). They verify migrations and rollback, role seeding, constraints, and
PostGIS. For local work, `npm run db:migrate:prod`,
`npm run db:rollback:prod`, and `npm run db:seed:prod` execute the compiled
database commands after `npm run build`.

The project-definition PDF includes `association_id` on `driver_profile`, but
the relational diagram omits it. Migration `003_driver_profile_association`
adds it as a nullable UUID, following the PDF's identifier convention. There is
no association entity/table in the relational diagram, so this field has no
foreign key until that relationship is defined.

## Local API development

From `backend/`, install dependencies and start the watch mode:

```sh
npm ci
npm run dev
```

The Compose environment uses the service hostnames `db` and `redis`. When
running Node.js directly on the host, set `DATABASE_URL` to a PostgreSQL host
such as `localhost` and `REDIS_URL` to `redis://localhost:6379` in `.env`.
Run the full test suite from the Compose API container (it includes temporary
PostgreSQL databases and Redis-backed OTP tests), or run the unit tests locally
without external services:

```sh
npm run test:unit
npm run typecheck
npm run build
```

```sh
docker compose exec api npm test
```

## Backend structure

```text
backend/
  src/
    config/       Environment, PostgreSQL, and Redis clients
    database/
      migrations/
      seeds/
    middlewares/  Request logging and centralized errors
    modules/      Feature modules as they are implemented
    utils/
    app.ts        Express application and HTTP routes
    server.ts     Dependency checks, startup, and shutdown
  tests/          HTTP integration tests
```

Role authorization middleware is available for future protected routes.
Ride-hailing business endpoints are outside this backend phase. Interactive
endpoint documentation is served from `/api-docs`.

## Frontend integration guide

The passenger app, driver app, and admin web app all use this same API. There
are no separate passenger or driver backends. Set the API base URL for the
environment and append the route paths shown below; do not use the PostgreSQL
or pgAdmin ports as API URLs.

| Frontend runtime | API base URL |
| --- | --- |
| Browser on the development computer | `http://localhost:3000` |
| Android Studio emulator | `http://10.0.2.2:3000` |
| Physical phone on the same network | `http://<computer-LAN-IP>:3000` |

For a physical phone, Docker must publish port `3000`, the computer and phone
must share a network, and the computer firewall must allow the connection.
Android's `localhost` points to the phone/emulator itself, not the development
computer.

The API currently does not enable CORS. A web app served from a different
origin (for example `http://localhost:5173`) should proxy `/v1` through its
development server to `http://localhost:3000`, then call relative paths such
as `/v1/auth/login/request`. For production, use a same-origin reverse proxy
or add an explicit allowlist of trusted web origins; do not enable unrestricted
wildcard CORS for authenticated requests. Native mobile HTTP clients are not
subject to browser CORS.

### Bootstrap administrator

The database seed creates an active admin account using `ADMIN_EMAIL` and
`ADMIN_PASSWORD` from `.env`. The local development defaults are
`admin@gofast.dev` / `GofastAdminDev123!`. Change both values in `.env` before
sharing the environment. The seed hashes the password with bcrypt; it is never
stored or returned in plaintext. Rerunning
`docker compose exec api npm run db:seed` updates the configured account's
password to the current `ADMIN_PASSWORD`.

The admin record has an email and password hash and no phone number. Passenger
and driver registration/login continue using phone OTP. Public registration
cannot create admin or support accounts. The admin web login uses
`POST /v1/auth/admin/login`.

Request body:

```json
{
  "email": "admin@gofast.dev",
  "password": "GofastAdminDev123!"
}
```

On success, the endpoint returns `data.user` and `data.tokens`. Invalid
credentials return the same generic HTTP 401 response. Never put the admin
password in frontend source code; it is entered by the administrator and sent
over HTTPS outside local development.

### Current capabilities and boundaries

- Passenger and driver registration, OTP login, refresh, and self-profile
  routes are shared.
- Registration accepts only `accountType: "passenger"` or `"driver"`.
  The `admin` and `support` roles are seeded; only the configured admin is
  created by the seed. Public registration cannot create admin/support accounts.
- Every authenticated role can read and update only its own profile.
- Driver registration creates a `pending` driver profile. There is no API yet
  to upload/review driver documents, approve drivers, register vehicles, or
  perform driver operations. A pending driver cannot log in.
- The admin frontend does not yet have endpoints for managing users, reviewing
  or approving drivers, managing fares, or viewing trips. Those screens cannot
  perform these actions against this backend yet.
- Trip requests, driver discovery, trip management, payments, wallets, ratings,
  and admin operations are not implemented.

### Frontend request and session contract

Send JSON with `Content-Type: application/json`. Successful API responses
generally wrap the payload in `data`; errors use
`{ "error": { "code": "...", "message": "..." } }` (an optional `details`
field may also be present). `/health` is the exception and returns its status
object directly.

For registration, first obtain explicit WhatsApp opt-in, then call
`POST /v1/auth/otp/request` with a name, E.164 phone, language (`fr` or `en`),
passenger/driver account type, and `"whatsappOptIn": true`. The code is logged
only when using the development provider; with the WhatsApp provider it is
sent through the configured Meta Authentication template. The OTP is never
returned by the API. Then call `POST /v1/auth/otp/verify` with the phone and
six-digit code. Registration creates the account but does not issue session
tokens.

For sign-in, obtain the user's WhatsApp opt-in and call
`POST /v1/auth/login/request` with the phone and `"whatsappOptIn": true`, then
`POST /v1/auth/login/verify`. The successful response contains
`data.user` and `data.tokens`, including `accessToken` and `refreshToken`.
Unknown/inactive accounts receive a generic request response and cannot
complete verification. Drivers must be approved before login is allowed.
The admin web app uses `POST /v1/auth/admin/login` with an email and password.
It receives the same access/refresh token structure; admin credentials are
seeded separately and never use the phone OTP endpoints.

Send the access token on protected requests:

```http
Authorization: Bearer <accessToken>
```

When an access token expires, send the current refresh token to
`POST /v1/auth/refresh`. Save **both** tokens from the response: refresh tokens
rotate, so the submitted refresh token cannot be reused. Access tokens last 15
minutes by default; refresh tokens last 30 days by default. Mobile clients
should keep tokens in platform-secure storage and must not log them. The API
currently returns tokens in JSON; it does not set an HttpOnly cookie.

`GET /v1/users/me` returns the authenticated user's own profile.
`PATCH /v1/users/me` accepts only `fullName` and/or `language`; phone and user
ID cannot be changed here. The API takes the profile owner from the token, not
from a client-supplied ID.

Use the interactive reference at `http://localhost:3000/api-docs` to inspect
schemas and try the implemented calls. For protected calls, use Swagger's
**Authorize** control and enter the access token.

## Passenger and driver registration

Registration uses the shared authentication API. Request a verification code:

```http
POST /v1/auth/otp/request
Content-Type: application/json

{
  "fullName": "Amani Example",
  "phone": "+243991234567",
  "language": "fr",
  "accountType": "passenger",
  "whatsappOptIn": true
}
```

`accountType` accepts `passenger` or `driver`; `language` accepts `fr` or `en`,
`phone` must use international E.164 format, and the client must show an
explicit WhatsApp opt-in before setting `whatsappOptIn` to `true`. A successful
request returns HTTP 202 with expiry and resend timing, but never includes the
OTP. The development provider writes the code to API logs; the WhatsApp
provider sends a Meta-approved Authentication template.

Verify the code to create the account:

```http
POST /v1/auth/otp/verify
Content-Type: application/json

{
  "phone": "+243991234567",
  "code": "123456"
}
```

Successful verification returns HTTP 201 and the created profile. Codes expire
after five minutes. The current abuse controls allow one request every 45
seconds, at most three requests per 15-minute window, and five verification
attempts per code. Invalid input returns 400, an existing phone returns 409,
expired or consumed codes return 410, and rate/attempt limits return 429.
Errors use `{ "error": { "code": "...", "message": "..." } }`.

Driver registration creates a driver account with
`driverVerificationStatus: "pending"` and an offline driver profile. Driver
onboarding and administrative approval are separate workflows. Registration
does not issue session tokens; users sign in through the separate login flow.
This API does not yet expose driver operations or a driver-approval workflow.

Run the registration integration suite against the Compose PostgreSQL and Redis
services:

```sh
docker compose exec api npm run test:registration
```

It creates a temporary database and uses an isolated Redis key prefix. The
PostgreSQL user needs `CREATEDB` permission. Redis OTP code logging and the
current request/attempt thresholds are development-phase behavior and should
be revisited when an SMS delivery provider and production abuse policy are
selected.

## OTP login and session tokens

Passengers and approved drivers request a login OTP with:

```http
POST /v1/auth/login/request
Content-Type: application/json

{
  "phone": "+243991234567",
  "whatsappOptIn": true
}
```

The client must obtain the user's explicit opt-in before sending this request.
The endpoint returns the same HTTP 202 response for unknown, inactive, or
unapproved accounts. Only eligible accounts receive an OTP; development mode
writes it to API logs, while WhatsApp mode sends the account-language Meta
Authentication template. OTP values are never included in the response.
Submit the code to `POST /v1/auth/login/verify` using
`{ "phone": "...", "code": "123456" }`.
Successful verification returns the user profile and a bearer access token
(HTTP 200). Invalid, expired, or exhausted OTP challenges return a generic
authentication failure so account eligibility is not disclosed.

Login is permitted for active accounts; drivers must also have an approved
driver profile. Pending drivers remain offline and cannot obtain a session
until approved. This does not add route-level role authorization.
Administrators use `POST /v1/auth/admin/login` with their email and password.
Their credentials are seeded from `ADMIN_EMAIL` and `ADMIN_PASSWORD`; they do
not sign in with a phone number or OTP.

Access tokens are HS256 JWTs with the user's `sub`, role, `iat`, and `exp`
claims. Their default lifetime is 15 minutes. Refresh tokens are opaque,
cryptographically random values; only an HMAC digest is used as the Redis key,
with the associated user ID stored until expiry. The default refresh lifetime
is 30 days. `POST /v1/auth/refresh` accepts `{ "refreshToken": "..." }` and
atomically replaces a valid refresh token, so the previous token cannot be
reused. Configure `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`,
`JWT_ACCESS_EXPIRES_IN`, and `JWT_REFRESH_EXPIRES_IN` in `.env`; production
must use different, non-default secrets. `tokens.expiresIn` and
`tokens.refreshExpiresIn` report the configured lifetimes in seconds.

Run the PostgreSQL/Redis-backed login and refresh integration tests with:

```sh
docker compose exec api npm run test:login
```

Like the registration tests, this creates a temporary database and uses
isolated Redis keys; the PostgreSQL user needs `CREATEDB` permission.

## Authentication, roles, and user profiles

Authenticated routes require `Authorization: Bearer <access-token>`. The
authentication middleware verifies the HS256 signature, expiry, subject, and
one of the supported roles (`passenger`, `driver`, `admin`, `support`). The
separate `authorizeRoles(...)` middleware can restrict routes by role and
returns HTTP 403 when a valid user lacks permission.

Every supported role can access their own profile:

```http
GET /v1/users/me
Authorization: Bearer <access-token>
```

Update the permitted fields with:

```http
PATCH /v1/users/me
Authorization: Bearer <access-token>
Content-Type: application/json

{
  "fullName": "Amani Example",
  "language": "fr"
}
```

Only `fullName` and `language` are accepted; phone numbers and user IDs cannot
be supplied as update fields. The profile target always comes from the
verified token subject. Missing/invalid/expired tokens return HTTP 401,
insufficient roles return HTTP 403, invalid profile input returns HTTP 400, and
deleted users return HTTP 404.

Run the profile integration suite against the PostgreSQL Compose service with:

```sh
docker compose exec api npm run test:profile
```

It uses a temporary database and requires `CREATEDB` permission.

## API endpoint summary

| Method | Path | Authentication | Frontend capability |
| --- | --- | --- | --- |
| GET | `/health` | None | Check that the API is running |
| POST | `/v1/auth/otp/request` | None | Request passenger/driver registration OTP |
| POST | `/v1/auth/otp/verify` | None | Verify OTP and create passenger/driver account |
| POST | `/v1/auth/login/request` | None | Request login OTP |
| POST | `/v1/auth/login/verify` | None | Verify OTP and issue session tokens |
| POST | `/v1/auth/admin/login` | None | Admin email/password login and session tokens |
| POST | `/v1/auth/refresh` | Refresh token in JSON body | Rotate refresh token and issue new session |
| GET | `/v1/users/me` | Bearer access token | Read the current user's own profile |
| PATCH | `/v1/users/me` | Bearer access token | Update current user's name/language |

No admin, driver-operation, vehicle, document-review, or ride endpoints are
available yet. The full request and response schemas are in Swagger UI at
`http://localhost:3000/api-docs`.
