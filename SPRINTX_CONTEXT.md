# SprintX project context

SprintX connects founders, investors, mentors, students, developers, recruiters, universities and startup communities. The product goal is to help people discover an idea, find collaborators or backing, and take part in projects and events. The first visitor journey introduces those benefits before asking anyone to create an account.

## Phase 0 audit

The baseline on main at `72331f3` had a clean working tree and two tracked files. The [README](README.md) describes the product and the [license](LICENSE) contains Apache 2.0 terms. Both remain unchanged. There were no app or service entry points, dependencies, version pins, environment files, container definitions, migrations, CI workflows, tests or development commands. There was no existing user data or schema to migrate in the checkout.

The source for the design is the SprintX master development specification v1.0 and the four mobile screenshot boards. The [screen inventory](docs/product/SCREEN_INVENTORY.md) distinguishes the 22 supplied views, including the password confirmation sheet and alternate inbox and profile states, from future backend requirements. Counts treat a repeated sign-in frame as one view.

## Current work

- **IMPLEMENTED** — [Flutter mobile foundation](apps/mobile/README.md) for Android and iOS. The visitor can open the tour, swipe or advance between five slides, skip to the welcome screen and navigate back. Register and Sign In open the [Phase 2 demo](docs/product/mobile-accounts.png). The visitor can use a temporary test account and a four-digit code shown on the device. Reloading discards changes.
- **APPROVED** — teal SprintX branding for the app. Reserve the 4i seal for corporate use. The local vectors are visual approximations pending original exports. The standalone logo and plan use different motto wording. Keep the supplied logo wording in artwork pending brand review.
- **IMPLEMENTED** — [Phase 3 social preview](docs/product/mobile-social.png) with in-memory articles, profiles, publishing, search, connections and a sample inbox.
- **PLANNED** — Firebase identity, API-backed social data, server-side access rules, durable notifications, realtime communication, ecosystem services, administration and AI.

## Before the next implementation

1. Confirm the production app identifiers and provide final artwork and copy. Compare the [rendered flow](docs/product/mobile-foundation.png) with the source boards.
2. Confirm the Firebase providers, account recovery method, privacy and consent rules, required registration fields and post-login destination. A four-digit recovery screen alone does not establish that the identity provider supports that workflow.
3. Review the permission matrix and MVP boundary before creating data contracts. Keep the SprintX user identifier distinct from the provider UID. Never assign privileges based solely on a displayed persona.
4. Expand the documentation alongside approved work. Start with roles and journeys, then review service design, data ownership, contracts, engineering standards, security, deployment and operational recovery. The master plan's full documentation tree is a roadmap. This first pass covers context, architecture, screens, milestones and mobile setup.

See the [architecture](ARCHITECTURE.md) for the stack and [phase plan](docs/implementation/PHASED_ROADMAP.md) for scope.
