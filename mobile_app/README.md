# GOFAST mobile

The Flutter project is one shared GOFAST app for passengers and drivers. It
uses a shared phone/OTP authentication flow and routes signed-in accounts to
separate passenger and driver areas based on the role returned by the API.
Passenger ride requests are prepared in the interface, but ride operations,
trip history and driver work operations are not available from the current
backend.

The design system uses the same `gofast-logo.png` as the admin frontend. Shared
controls and presentation widgets are in `lib/core/widgets/gofast_ui.dart`, and
color and typography tokens are defined in `lib/core/theme/app_colors.dart`
and `lib/app/theme/app_theme.dart`.

## Authentication and roles

- Registration requests and verifies OTPs through `/v1/auth/otp/request` and
  `/v1/auth/otp/verify`. Registration does not create a session.
- Passenger and driver login share `/v1/auth/login/request` and
  `/v1/auth/login/verify`.
- Before requesting or resending an OTP, the user must explicitly consent to
  receive the verification code by WhatsApp; the app sends that consent with
  both registration and login requests.
- After login, the app fetches `/v1/users/me` and checks the server's role
  before routing to `/passenger` or `/driver`. Each role route redirects if the
  authenticated server profile has another role.
- Access and refresh tokens are stored together in Flutter Secure Storage.
  Protected requests attach the access token; a 401 triggers one refresh
  request, saves both rotated tokens, and retries the original request once.
  If refresh fails, credentials are cleared and the app returns to welcome.
- OTP values are never displayed or logged by the app. In development, inspect
  the backend logs with `docker compose logs -f api`.

Driver registration creates a pending profile. The current backend has no
document submission or administrator approval endpoints and rejects pending
drivers at login. A driver can enter the driver area only after the backend
allows login and returns `role: "driver"`. There is no admin-created account
provisioning endpoint in this backend phase.

## Driver onboarding boundary

After driver OTP registration, the app shows the returned personal details and
`driverVerificationStatus` and opens a separate onboarding area without
creating a login session. The current `pending` response is shown as an
incomplete application. It is not treated as submitted for review or approved.

The project definition specifies an identity document photo, a driving licence,
and a selfie. It also names driver national ID number, licence number and
expiry, plus vehicle type, plate, make, model and colour. The current database
stores the first three driver fields, but has no document table or vehicle
table. The onboarding form therefore leaves its information fields optional
until backend validation rules exist. The project calls for a vehicle file but
does not specify its document type, so that file is explicitly optional and
marked for confirmation.

File selection supports JPG, JPEG, PNG, WEBP, HEIC and PDF, with a 10 MiB
client-side size limit. Selfies must be images. Selection and previews are
local to the onboarding flow; no document is persisted to session storage,
logged, or sent anywhere. Camera access is requested only when the user taps a
photo action; the system file picker is used for document selection. The
`DriverOnboardingRepository` and `DriverOnboardingDataSource` contracts are
ready, but the current data source returns an explicit unavailable error for
all status, save, upload and submit operations. A selected file is never shown
as uploaded, and the app never fabricates review reasons or dates.

The status UI can render incomplete, documents awaiting submission, pending
review, approved, rejected and resubmission-required states when supplied by a
future backend. The current registration response only supports the incomplete
state. Its `pending` value does not prove that documents reached an
administrator.

The Flutter tests use mocked API responses for registration, login, token
rotation, session expiration, logout, and role routing. Real OTP delivery and
approved-driver login require the backend's PostgreSQL/Redis integration
environment; Docker is not installed in the current development environment,
so those backend integration tests could not be run here. The backend already
contains registration and login integration coverage; run it with
`docker compose exec api npm run test:registration` and
`docker compose exec api npm run test:login` when Docker is available.

## Passenger experience

The passenger area has separate Accueil, Mes courses and Profil tabs. Accueil
uses the authenticated profile name and provides a destination entry point,
moto-taxi/taxi options, and a reserved map area with no fabricated nearby
drivers. Ride preparation collects pickup, destination and vehicle choice, then
stops with an explicit unavailable message when confirming; no ride request or
matching call is made. Trip history has loading, empty and error states. The
current app shows the unavailable-service error because no trip-history API
exists.

Profile reads the authenticated `/v1/users/me` model and updates only `fullName`
and `language` through `PATCH /v1/users/me`. The phone is displayed read-only;
the UI sends neither phone nor user ID in the update request.

## Driver experience

The driver has a separate Accueil, Courses, Revenus and Profil navigation
structure. Home is personalized from the authenticated profile. Availability,
active and incoming trips, trip history, earnings and vehicle details are
explicitly marked unavailable; the app does not generate sample requests,
counts or amounts. The availability action explains that no remote change was
saved. `DriverOperationsRepository` defines the contracts for these future
operations and its current data source reports them as unavailable.

Driver access is role guarded in the router. The current `/v1/users/me`
response does not include driver verification status, while login and refresh
are backend gated for approved drivers. When restoring an existing driver
session, the app performs a token refresh so the backend can re-check current
eligibility, and stores the rotated access and refresh tokens. A rejected or
pending driver cannot use driver operations; pending registration remains in
the separate onboarding flow and does not create a session. The mobile app
does not show an approval badge because no verification status is returned to
the authenticated profile endpoint.

The backend currently has no driver availability, trip discovery/response,
active trip, driver trip history, earnings, or vehicle endpoints. The UI
contracts and screens are ready for those integrations, but operational
workflows cannot be verified until the backend exposes them.

## Maps and location

Map rendering uses `flutter_map` behind the shared `GoFastMapView`. It is
BSD-3-Clause licensed, pure Flutter, and renders raster tiles from a selected
provider. The renderer has no usage fee; the tile service sets its own access
terms, attribution, quotas and prices. The provider is configured at
build/run time, not in source:

```powershell
flutter run --dart-define=MAP_TILE_URL=https://provider.example/{z}/{x}/{y}.png?key={key} --dart-define=MAP_API_KEY=your-restricted-provider-key --dart-define=MAP_ATTRIBUTION="Provider and map data contributors"
```

For local browser development, the repository's **GOFAST mobile (Chrome, dev)**
VS Code launch profile configures the public OpenStreetMap tile endpoint and
its attribution. This public endpoint is for temporary, low-volume development
only; use a provider whose terms support GOFAST before production.

Without both the tile URL and attribution, screens show a configuration state
rather than loading demo or fabricated map data. A provider key is delivered to the mobile client
and must be treated as a public, restricted key; apply provider-side app and
quota restrictions. Do not commit it. `flutter_map` uses raster tiles, so
style design and vector-layer behavior remain owned by the tile provider.

Provider review:

- **MapLibre** is an open-source BSD-3-Clause vector renderer with no SDK fee
  or key requirement. It was evaluated for GPU rendering and flexible vector
  styles. It is not selected in this iteration because its current Windows
  native asset hook stalled during test setup in this environment.
- **flutter_map + a production raster tile service** is the current
  foundation. It is BSD-3-Clause and vendor-neutral; MapTiler is a compatible
  option with request-based pricing and a free non-commercial tier. Confirm a
  provider plan permits GOFAST commercial use before release. Raster tiles are
  simpler and broadly supported, while vector styling and heavier overlays are
  less flexible than MapLibre.
- **Google Maps Platform** offers documented map, geocoding, and driving
  directions coverage for Congo — Kinshasa. Its Flutter SDK requires a
  configured API key and billing; charges depend on billable SKU and usage.
  It remains a viable alternative if field checks show it best fits GOFAST.
- **OpenStreetMap data** is usable with attribution, but the public OSM tile
  servers are best-effort, capacity-limited, and may block harmful usage. They
  are not the production tile service for this app. OSM data, tiles, search,
  and routing each have separate services and terms; do not assume one public
  endpoint provides a commercial production bundle.

Location uses Geolocator only after the passenger taps “Utiliser ma position
actuelle”. Android requests foreground coarse/fine location; no background
location permission or service is declared. Denied, permanently denied,
disabled services, timeout, and unavailable-position cases have user-facing
messages and settings actions where applicable. The current position may fill
the pickup with coordinates; address reverse-geocoding is not connected. A
configured map can provide coordinate selection for pickup or destination.
The service abstraction also exposes a foreground-only position stream for a
future active driver screen; no continuous tracking starts now.
`GeocodingService` and `RoutingService` define future provider contracts for
place search, reverse geocoding, route geometry, distance and duration. They
have no connected implementations yet.

No routing, geocoding, driver discovery, trip, or location tracking endpoint
exists in the current backend. The app therefore displays no routes, trip
progress, or driver locations. Map tile rendering requires network access and
a configured provider. Verify actual tile availability and route/geocode
quality in GOFAST operating cities before selecting a paid provider or
enabling navigation.

## API URL

The API URL can be overridden with the `API_BASE_URL` Dart define. By default,
the app uses `http://localhost:3000` in a browser or desktop build, and
`http://10.0.2.2:3000` in a native Android build (the Android emulator's route
to the development computer). The backend allows local browser origins in
development so Flutter web can make API requests.

For a physical Android phone on the same network, use the computer's LAN
address:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000
```

Replace the example address with the development computer's LAN IP. The phone
and computer must be on the same network, the API must publish port 3000, and
the computer firewall must allow the connection. Android `localhost` refers to
the phone itself.

For a production build, pass the deployed HTTPS URL:

```powershell
flutter build appbundle --dart-define=API_BASE_URL=https://api.example.com
```

Android cleartext HTTP is enabled only in the debug manifest for local
development. Release builds do not opt in to cleartext traffic; use HTTPS.

## Run

From this directory:

```powershell
flutter pub get
flutter run
```

The backend should be running separately. See the repository root README for
Docker/API startup details and the currently supported endpoints.
