# Mobile screen inventory

The four screenshot boards supplied with the v1.0 plan contain 23 frames and 22 distinct views. Board A runs left to right from splash to sign-in. Board B repeats A8 at larger scale. Boards C and D cover the feed and investor profile. IDs below are local design references. All frames target Flutter on Android and iOS. No desktop layouts were supplied.

## First pass

![Rendered visitor flow](mobile-foundation.png)

Visitor access, no account, permissions, network calls or persistence. The routes below are local navigation choices for the foundation. The splash requires an explicit action. A fresh launch starts there. Back from the tour returns to splash. Back from welcome returns to the last viewed slide. Swiping right revisits earlier slides. Do not auto-dismiss a slide.

| ID | View and purpose | Entry and route | Acceptance check |
| --- | --- | --- | --- |
| A1 | Introduce SprintX with the teal mark and startup tagline | Launch at `/` | The labeled arrow opens A2 once. |
| A2 | Introduce the startup journey with an idea illustration | A1 → `/onboarding`, page 1 | Next shows the launch scene. Skip opens A7. |
| A3 | Illustrate launch from a laptop | Page 2 | Next shows hubs. The supplied caption repeats A2. |
| A4 | Explain collaboration in hubs | Page 3 | Next shows investor discovery. |
| A5 | Explain investor discovery and funding | Page 4 | Next shows community benefits. |
| A6 | Invite community participation | Page 5 | Next and Skip both open A7 without running past page 5. |
| A7 | Welcome and account choices | Any Skip or final Next → `/welcome` | Register opens B9 and Sign In opens B8. Back returns to welcome. |

**Foundation status** — UI and local navigation only. The teal SprintX logo supersedes the purple mockup. Keep the corporate 4i seal separate. Restore the broken word “Kickstart” and omit decorative quotation marks. Confirm whether the duplicated caption should change before final copy review.

All five slides support Skip, Next and horizontal swipe. Check screen-reader labels, visible focus, safe areas, 48 logical pixel targets, text enlargement and small screens. These bundled screens have no API loading, empty or permission-denied state. Missing artwork is a build/test failure. The notch in the illustration is decorative. Device status bars and keyboard belong to the OS.

## Phase 2 account preview

![Local account screens](mobile-accounts.png)

B8 and B9 use `/sign-in` and `/register`. B10–B13 share `/recover`. Code entry, password entry and the success sheet require an in-memory challenge. Back from either entry step discards that challenge and returns to email entry. Completion returns directly to sign-in. See [demo instructions](../../apps/mobile/README.md) for test data.

The following table separates the screen behavior from requirements for production. Only the local demo is implemented. No provider, server validation, authorization or email delivery is connected.

| Frame / screen | User and entry | UI, action and expected outcome | Data, validation and failures |
| --- | --- | --- | --- |
| A8 = B8 · Sign in | Visitor from A7 or B9 | Email, obscured password, remember option, provider buttons, recovery and sign-up links. Enter the app only after authorization. | Firebase provider selection pending. Validate email and required values. No raw password storage. Handle cancellation, failure and suspended accounts. |
| B9 · Create account | Visitor from A7 or B8 | Name fields, username, email, date, phone with country selector, password visibility, Register and Login. Prevent double submits. | Identity and profile services. Confirm required fields, age policy, uniqueness and consent before collecting. Report invalid formats and conflicts. |
| B10 · Forgot password | Visitor from B8 | Validate email and continue with a generic response regardless of account existence. | Recovery provider, rate limits, retry on failure. |
| B11 · Email verification | Recovery from B10 | Mask address, support paste and resend, block incomplete submission. | Four circles shown. Confirm provider support before using code UX. Handle expiration, throttling and invalid codes. |
| B12 · Reset password | Verified recovery session | Reveal toggles and matching new password entries. Reject mismatch. | Provider policy and valid reset proof required. Confirm previous-password rule. Expired proof restarts recovery. |
| B13 · Success sheet | Confirmed reset from B12 | Done returns to sign-in with recovery history cleared. | Show only on server success. Never display passwords. |

## Phase 3 social preview

![Local social screens](mobile-social.png)

C15 opens at `/home` after demo sign-in. Search, connections, community and the personal profile are local tabs. Publishing at `/home/publish` returns to the feed. C19 uses `/home/article/:id` and D53–D56 share `/home/member/:id`. Open James Ronald from Profile or Explore for all four investor tabs. Startup profiles use the same layout without the investment tab.

C16–C18 are combined in `/home/notifications` with sample mentions, replies, a photo, connection decisions and archive actions. File downloads, settings, live delivery, public contact fields, profile editing, external requests and real payments remain outside the demo. The table records the target designs and production requirements. Additional tabs and composer layouts are provisional.

| Frame / screen | User and entry | UI, action and expected outcome | Data, validation and failures |
| --- | --- | --- | --- |
| C15 · Home | Member after sign-in | Search, location selector, filters, Trending Articles and Connections, badges and five bottom destinations. Opening a card leads to C19. | Feed, network, unread counts. Allow manual location if permission is denied. Handle empty filters and pagination. |
| C16 · Notifications | Member from bell | All, Mentions and Replies, unread status, settings, mark read, accept or decline, swipe archive. Update counts after success. | Recipient authorization, inbox and request state. Restore failed actions. |
| C17 · Image notification | Member in inbox | Render shared image with actor, time and group context. Keep text if image fails. | Validate media and group visibility. No preview for revoked access. |
| C18 · Replies and files | Member in inbox | Show reply snippets, comment context, attachment details and overflow menu. Open authorized content only. | Confirm filter-to-frame mapping. Handle deleted targets and failed downloads. |
| C19 · Article | Member from card | Swipe media, show rating, author, title and body. Back preserves feed position. | Article and author visibility. Handle removed content. |
| D53 · Bio | Member viewing investor | Header, counts, contact and social controls, Follow, Connect, expandable About and Status, recent articles. | Privacy-filtered profile, network and posts. Respect blocks, hidden contact data and pending requests. |
| D54 · Passion | Profile tab | Show category chips. Confirm whether editing is owner-only before enabling changes. | Taxonomy and public interests. Show an empty list safely. |
| D55 · Community | Profile tab | Show participation, View and Request join. Do not duplicate pending requests. | Membership visibility and eligibility. Handle closed groups. |
| D56 · Portfolio | Profile tab | Show investments and Request Offer. Clarify monthly amount, currency and offer meaning before activation. | Public portfolio and offer permissions. No inferred purchase or transfer. |

For planned remote screens, announce progress, retain non-sensitive input on recoverable failures, and prevent repeat mutations. Provide empty and offline states with an explicit retry where safe. On denied access, omit protected content. All four profile tabs share the same header and should preserve the viewed person. Confirm copy, post-login destination, guest access, provider buttons, deep links and unseen bottom destinations before implementation.

See the [roadmap](../implementation/PHASED_ROADMAP.md) and [project context](../../SPRINTX_CONTEXT.md).
