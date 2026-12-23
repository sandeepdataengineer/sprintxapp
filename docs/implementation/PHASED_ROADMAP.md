# SprintX delivery phases

Use the [screen inventory](../product/SCREEN_INVENTORY.md) to select one testable flow at a time. The greenfield [audit](../../SPRINTX_CONTEXT.md) found no existing systems to integrate. Preserve the root product introduction and license. New components should follow the [target boundaries](../../ARCHITECTURE.md) when needed.

```mermaid
flowchart LR
  P0[0 Audit] --> P1[1 Foundation] --> P2[2 Identity]
  P2 --> P3[3 Social] --> P4[4 Communication]
  P4 --> P5[5 Ecosystem] --> P6[6 Ticketing]
  P6 --> P7[7 AI] --> P8[8 Release]
```

| Phase | Status and scope | Review before moving on |
| --- | --- | --- |
| 0 | Audit and first documentation pass delivered | Check screen-to-journey mapping, original artwork, proposed routes and unresolved product decisions. Expand the documentation set as contracts become defined. |
| 1 | Mobile foundation implemented for A1–A7 | Validate the [test and build steps](../../apps/mobile/README.md) and review on physical devices. Backend configuration, health checks, migrations, Docker, optional web workspaces and CI remain separate foundation work. |
| 2 | Local B8–B13 test flow implemented, including a four-digit preview code. Firebase and backend integration remain planned. | Confirm provider support, session expiry, recovery and account linking. Exercise valid, denied, expired and suspended states against a test backend. |
| 3 | Local profiles, feed, publishing, reactions, search and connections implemented. Backend work remains planned. | Review C15, C19 and public profile visibility in D53–D56. Check owner, viewer and blocked-user behavior. Defer investment offers pending policy. |
| 4 | Inbox UI previewed with fixtures. Delivery, media storage and chat remain planned. | Check C16–C18, durable delivery, retries, reconnects, membership and revoked attachment access. |
| 5 | Planned communities, startup showcases, hubs, learning, mentoring, recruiting and investor discovery | Review membership and moderation rules. Confirm D55 and any location provider terms. Define marketplace scope separately. |
| 6 | Planned events, bookings, Razorpay and tickets | Verify duplicate payment events, failed bookings, refunds and concurrent check-in attempts. Confirm organizer responsibilities. |
| 7 | Planned Gemini discovery and scoped MCP tools | Review permitted data, quality, cost, access checks and fallback behavior when the provider is unavailable. |
| 8 | Planned production readiness | Verify environment isolation, least privilege, administration and moderation controls, accessibility, load measurements, backup restore, alerting, incident handling and rollback. |

Admin capabilities and audit records should accompany each relevant domain. The MVP cut, service contracts, release dates, traffic targets and recovery guarantees remain open. No deployment is implied by the order above.
