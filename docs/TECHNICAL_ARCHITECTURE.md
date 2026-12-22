# Street Zaika Technical Architecture

## 1. System overview

Street Zaika is a multi-client street-food discovery platform. The repository is a monorepo containing one shared HTTP API, two user-facing client implementations, an administration console, seed/import tooling, and product documentation.

```mermaid
flowchart LR
  Web[Next.js website] -->|HTTPS JSON / Bearer JWT| API[Flask API]
  Admin[Next.js admin console] -->|HTTPS JSON / staff JWT| API
  App[Flutter mobile app] -->|HTTPS JSON / Bearer JWT| API
  API --> DB[(PostgreSQL production\nSQLite local/test)]
  API --> SMTP[SMTP provider]
  API --> RZ[Razorpay]
  API --> Maps[Google Maps key / map tiles]
  API --> Push[Push notification provider]
  API --> Cache[Filesystem cache\nRedis-ready rate-limit storage]
```

The API is the system of record. The website, admin console, and mobile app do not own separate business data stores.

## 2. Repository topology

| Area | Responsibility | Runtime/deployment |
|---|---|---|
| `backend/` | Flask REST API, ORM models, migrations, authentication, moderation, payments, import scripts | Python 3.11, Gunicorn, Render |
| `frontend/` | Public website and `/admin` staff console | Next.js 16, React 19, Vercel/static-compatible build |
| `mobile/` | Current Flutter Android/iOS app | Dart/Flutter, native Android/iOS builds |
| `flutter/` | Older/parallel Flutter implementation | Retained legacy client; should not be treated as the primary app without confirmation |
| `data/` | Jaipur source datasets and data documentation | Offline import input |
| `docs/` | Product and UI specifications plus this architecture | Project reference |
| `archive/` | Superseded prototypes/tooling | Reference only |

## 3. Backend architecture

### Application bootstrap

`backend/run.py` loads environment variables and creates the Flask app through `create_app()` in `backend/app/__init__.py`.

Application initialization configures:

- SQLAlchemy and Flask-Migrate/Alembic.
- CORS for website and mobile clients.
- Flask-SocketIO for realtime-capable infrastructure.
- Flask-Limiter for IP/user rate limits.
- Filesystem caching locally, with a Redis-compatible rate-limit URI available for scale-out.
- ProxyFix for Render/edge proxy headers.
- Common JSON serialization, finite-number validation, security headers, and JSON API errors.

### Route modules

| Module | URL namespace | Main capabilities |
|---|---|---|
| `backend/app/routes/main.py` | `/api` | Public cities, vendors, search, trails, reviews, reels, app configuration, contact, reports, submissions |
| `backend/app/routes/auth_api.py` | `/api/auth`, `/api/favorites`, `/api/saved`, `/api/user` | Registration, login, profile, password/email verification, account deletion, favorites, saved vendors, user activity |
| `backend/app/routes/premium_api.py` | `/api/premium`, `/api/payments` | Premium status/plans, Razorpay order creation, signature verification, webhook activation |
| `backend/app/routes/admin_api.py` | `/api/admin` | Staff login, RBAC, dashboard, CRUD/moderation, imports/exports, settings, notifications, Premium administration |

All API errors follow the shape `{ "error": string, "code": string }`. Public write endpoints are rate limited.

### Domain model

The principal entities in `backend/app/models.py` are:

```mermaid
erDiagram
  CITY ||--o{ VENDOR : contains
  USER ||--o{ RATING : writes
  VENDOR ||--o{ RATING : receives
  USER ||--o{ FAVORITE : saves
  VENDOR ||--o{ FAVORITE : is_saved
  USER ||--o{ SAVED_VENDOR : saves
  VENDOR ||--o{ SAVED_VENDOR : is_saved
  USER ||--o{ VENDOR_SUBMISSION : submits
  USER ||--o{ PAYMENT : makes
  SUBSCRIPTION_PLAN ||--o{ PAYMENT : prices
  USER ||--o{ SUBSCRIPTION_EVENT : owns
  VENDOR ||--o{ REPORT : reported
  USER ||--o{ REPORT : files
  ADMIN_USER ||--o{ SUBSCRIPTION_EVENT : audits
```

Core content is organized around `City`, `Vendor`, `Category`, `Trail`, `Review/Rating`, and `Reel`. User lifecycle data includes `User`, verification/auth-code records, favorites, saved vendors, submissions, reports, contact messages, and push preferences. Staff operations use `AdminUser` with audit-oriented payment/subscription records.

### Authentication and authorization

- Consumer authentication uses a signed Bearer JWT issued by the API.
- Passwords are stored as Werkzeug password hashes.
- `token_version` invalidates older consumer tokens after password changes/resets.
- Admin authentication uses a separate JWT audience and a 24-hour staff token.
- Admin authorization is area-based and separates read permissions from write permissions.
- Roles currently include `super_admin`, `moderator`, `support`, `city_manager`, and `app_manager`.
- Personal data exposure is additionally gated by whether the staff role can read users.

### Premium/payment flow

1. A verified user requests an order for a stored subscription plan.
2. The API creates the Razorpay order using the server-side plan amount.
3. The client completes checkout.
4. The client calls `/api/payments/verify`; the API validates the Razorpay signature and fetches provider state.
5. Razorpay also calls `/api/payments/webhook`; a valid webhook activates the pass if the app was closed.
6. The API extends `User.premium_until` and records `Payment`/`SubscriptionEvent` history.

Premium visibility is enforced in API serialization, so clients cannot unlock content merely by hiding a UI lock.

## 4. Web architecture

The `frontend/` application uses the Next.js App Router.

### Public website

Routes cover home, city discovery, vendor detail, search, reviews, trails, reels, contact, submission, authentication, account, Premium, legal pages, and app download. Server-side API helpers are available for pages that need server data; browser-side helpers use Axios/fetch and the public API URL.

Shared concerns are implemented through:

- `AuthContext` for consumer session state.
- `ConfigContext` for API-provided app configuration/settings.
- Shared shell components for navigation, footer, banners, strips, social links, and support.
- Leaflet/react-leaflet for maps.
- Framer Motion/Motion for interaction animation.
- Tailwind CSS plus local global styles.

### Admin console

The `/admin` route group is a role-aware operational UI. It has pages for dashboard, submissions, vendors, cities, categories, trails, reviews/ratings, users, inbox, reports, reels, app settings, staff, and Premium plans/subscribers/payments. `AdminAuthProvider`, admin API helpers, and server-returned permissions control access and page visibility.

### Web packaging

The project includes Capacitor Android/iOS dependencies in `frontend/package.json`, but the repository README identifies Flutter `mobile/` as the mobile product. Capacitor should therefore be considered optional/legacy until the team confirms a web-to-native packaging plan.

## 5. Mobile architecture

`mobile/` is the current Flutter client according to the repository documentation.

```text
Flutter app
  main.dart / app.dart
    go_router navigation
      screens and views
        providers/state (Provider)
          services/street_zaika_api.dart
            core/api_client.dart
              Flask API
```

Client layers:

- `core/`: API base URL, HTTP client behavior, routing, theme, formatting, external links.
- `models/`: typed representations of vendors, cities, users, reviews, trails, app content, and Premium data.
- `services/`: API integration, local persistence, geolocation, and Razorpay checkout.
- `state/`: Provider-based auth, cities, vendors, favorites, notifications, preferences, app config, and Premium state.
- `screens/` and `views/`: feature screens and navigation shells.
- `widgets/`: reusable cards, pickers, browser components, and common UI.

Local storage uses secure storage for secrets/tokens and shared preferences for non-sensitive preferences/cache. Maps use `flutter_map`; location uses `geolocator`; checkout uses `razorpay_flutter`.

The sibling `flutter/` folder contains a similar but older architecture and fewer current features. It should either be formally archived or designated as a second supported client; otherwise fixes can drift between the two apps.

## 6. Deployment architecture

```mermaid
flowchart TB
  Git[Git repository] --> Render[Render blueprint]
  Git --> Vercel[Vercel frontend deployment]
  Render --> API[Gunicorn Flask service]
  API --> PG[(Managed PostgreSQL)]
  Vercel --> Web[Next.js website/admin]
  Web --> API
  MobileBuild[Flutter CI/release build] --> Stores[Android/iOS distribution]
  Stores --> API
```

### Backend deployment

`render.yaml` deploys `backend/`, installs Python requirements, runs `flask db upgrade`, and starts:

```text
gunicorn -w 1 --threads 16 --timeout 60 run:app
```

The single worker is intentional for the current Socket.IO/rate-limit setup. If worker count or service count increases, rate-limit storage and realtime coordination should move to Redis or another shared service.

### Frontend deployment

The website is built from `frontend/`. `NEXT_PUBLIC_API_URL` points it at the deployed Flask API. Vercel is the intended host according to the repository README.

### Database lifecycle

Alembic migrations are the authoritative schema mechanism. Local development may use SQLite; production requires `DATABASE_URL` and PostgreSQL. Seed/import scripts are separate from application startup and must not be used destructively against production.

## 7. Configuration and integrations

Important configuration groups:

- Runtime/security: `APP_ENV`, `SECRET_KEY`, `DATABASE_URL`, CORS origins, proxy/IP settings.
- Email: SMTP host, port, credentials, sender, and security mode.
- Payments: Razorpay key ID/secret/webhook secret.
- Maps: Google Maps browser/API key.
- Client: `NEXT_PUBLIC_API_URL` and Flutter `--dart-define=API_BASE_URL=...`.
- Operations: rate-limit storage URI, admin bootstrap credentials, minimum app version, maintenance mode, notification settings.

Razorpay and SMTP credentials are entered in the admin panel (Super Admin only) and stored encrypted in `app_settings` with a key derived from `SECRET_KEY` (`app/integrations.py`); the environment variables are only a fallback. All other secrets must remain in Render/Vercel/native build secret configuration and out of source control.

## 8. Main runtime flows

### Browse vendors

```text
Client -> GET /api/cities or /api/vendors
       -> Flask route/query filters
       -> SQLAlchemy -> PostgreSQL/SQLite
       -> serializer applies public/premium visibility
       -> JSON response
       -> web/mobile renders cards, lists, map, or detail
```

### Community submission

```text
Client -> POST /api/submit-vendor
       -> validation + rate limit
       -> VendorSubmission(status=pending)
       -> admin submissions queue
       -> staff approve/edit or reject
       -> Vendor becomes public only after moderation
```

### Staff moderation

```text
Admin login -> staff JWT -> area/read/write permission checks
            -> admin CRUD/moderation endpoint
            -> database transaction
            -> client refreshes dashboard/list state
```

## 9. Strengths and current risks

### Strengths

- One API contract shared by web, admin, and mobile.
- Database migrations are explicit and production startup validates critical configuration.
- Premium access is enforced server-side.
- Separate consumer and staff authentication boundaries.
- Role permissions are represented in the API and exposed to the admin UI.
- Payment verification supports both synchronous checkout confirmation and webhooks.

### Risks / recommended follow-up

1. **Duplicate Flutter apps:** formally select `mobile/` as canonical and archive/remove `flutter/`, or document both release tracks.
2. **Single Gunicorn worker:** move rate limiting/cache/realtime coordination to Redis before horizontal scaling.
3. **Media storage:** vendor images and reel uploads should use object storage/CDN for production scale rather than application-local storage.
4. **Observability:** add structured logs, error tracking, request IDs, health/readiness endpoints, and payment webhook metrics.
5. **Testing:** keep API contract tests shared across web/mobile expectations, add migration smoke tests, and cover Premium authorization and webhook idempotency.
6. **API schema:** publish OpenAPI or generated client contracts to prevent drift between JavaScript and Dart clients.
7. **Background jobs:** move email, push notifications, bulk imports, and heavy ML/recommendation work to a queue when volume grows.
8. **Data quality:** normalize vendor opening hours, categories, price ranges, and verification fields before adding more cities.
9. **Secrets and uploads:** enforce production object-storage URLs, content-type validation, malware scanning, and signed upload/download URLs for user media.

## 10. Recommended target architecture

The near-term target should preserve the existing modular monolith while making its boundaries explicit:

```text
Clients (Next.js web/admin, Flutter mobile)
              |
        API gateway / HTTPS
              |
 Flask modular monolith
   public | auth | admin | premium | content
              |
 PostgreSQL + Redis + object storage
              |
 SMTP | Razorpay | Maps | push provider
```

This keeps deployment and domain logic simple while solving the main scale risks. Splitting into microservices is not currently justified; the current domain is better served by a well-tested modular API with shared contracts, background jobs, and managed infrastructure.
