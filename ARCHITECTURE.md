# SprintX architecture

## Running mobile foundation

All code is under [apps/mobile](apps/mobile/README.md). The app runs without API keys, external authentication, persistent accounts, location permissions or a backend. Only bundled artwork and fonts are read at runtime.

```mermaid
flowchart LR
  Entry[main.dart] --> Scope[Riverpod ProviderScope]
  Scope --> App[MaterialApp.router]
  App --> Router[GoRouter]
  Router --> Splash[Splash]
  Splash -->|Start tour| Tour[Five pages]
  Tour -->|Skip or last Next| Welcome[Welcome]
  Welcome --> Register[Demo registration]
  Welcome --> Login[Demo sign-in]
  Register --> Login
  Login --> Recover[Enter test email]
  Recover --> Verify[Check displayed code]
  Verify --> Reset[Replace demo password]
  Reset --> Login
  Login -->|Demo match| Home[Home feed]
  Home --> Articles[Reader and composer]
  Home --> Network[People and startups]
  Home --> Inbox[Local inbox]
  Inbox -->|Accept| Network
```

The app-level provider owns and disposes the router. The tour owns its transient page controller. Navigation uses a stack so returning from welcome keeps the selected slide. A cold start resets the tour. A Riverpod provider owns the [in-memory account fixture](apps/mobile/lib/features/auth/preview_accounts.dart). The recovery screen owns a short-lived challenge and discards it on exit. No password or code is in the URL. The app issues no credentials and makes no identity requests. Replace this fixture with reviewed provider and backend integrations before offering account access. When API work begins, introduce Dio behind feature repositories and expose state through Riverpod. Keep tokens, privileged operations and account decisions outside widgets.

## Local social preview

The sign-in fixture gates the `/home` route and its children. [Riverpod controllers](apps/mobile/lib/features/social/social_state.dart) hold articles and relationships. The [local inbox](apps/mobile/lib/features/social/inbox.dart) updates the same connection state on acceptance. Signing out invalidates these providers. This navigation guard provides no server authorization. No member data, media, messages or offers are sent to a server. Production needs reviewed API contracts and resource-level authorization.

## Target system from the v1.0 plan

These boundaries are planned. Only the Flutter client exists in this checkout.

| Component | Responsibility and boundary |
| --- | --- |
| Clients | Flutter on Android and iOS. Separate Next.js user and admin apps in a TypeScript workspace with shared UI, API types and configuration. Never connect a client directly to the database. |
| Identity | Firebase Authentication issues ID tokens. Firebase Admin verifies tokens on the server. The API maps the Firebase UID to a SprintX account, checks status and enforces action and resource permissions. |
| Core API | Modular FastAPI monolith with versioned REST under `/api/v1/`. Pydantic schemas validate requests. Services enforce business rules and transaction boundaries. Repositories use SQLAlchemy and reviewed Alembic migrations. |
| Data and discovery | RDS PostgreSQL holds durable data. Start search with full-text indexes and pg_trgm. Evaluate pgvector during AI work. Use UTC, reviewed keys and constraints, and integer paise for INR. |
| Communication | A dedicated FastAPI WebSocket service verifies membership and persists messages before acknowledging them. Redis handles presence and coordination. Reconnect from durable records. |
| Events and notifications | Commit business data and outbox records together. Workers consume SQS jobs with deduplication, bounded retries and dead-letter handling. Persist the inbox and apply preferences before FCM push or SES email. Use EventBridge where scheduling or routing warrants it. |
| Media and maps | Authorize short-lived uploads to private S3, validate files and ownership, then allow scoped downloads via CloudFront or signed URLs. MapLibre needs a reviewed tile provider and attribution plan. |
| Payments | Confirm inventory on the server, verify Razorpay signatures and webhook events, reconcile retries and issue a ticket once. Check an opaque QR token and consume the ticket atomically. |
| Future AI | Isolate Gemini in a separate service. Limit MCP tools to authorized internal operations. Keep core journeys available without AI. |

## Delivery and trust boundaries

The proposed deployment uses Docker images in ECR, separate ECS Fargate services, ALB and WAF in Mumbai, private RDS and Redis, Terraform per environment, GitHub Actions with AWS OIDC, Secrets Manager, KMS, CloudWatch and CloudTrail. Review access, logs, restore tests and rollback before deployment. No environment or AWS resource was provisioned by this work.

Primary hosting in India does not settle where external providers process identity, push, mail, maps, AI and payment data. Document provider locations, consent, retention, deletion and export before enabling transfers. Keep service credentials off devices. The planning figure of 100,000 registrations needs separate measurements of concurrency, traffic, media and recovery targets before sizing.

See [project context](SPRINTX_CONTEXT.md), [screen dependencies](docs/product/SCREEN_INVENTORY.md) and [delivery order](docs/implementation/PHASED_ROADMAP.md).
