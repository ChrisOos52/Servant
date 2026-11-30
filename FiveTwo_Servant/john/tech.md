# Wealth Advisor: Technical Checklist (tech.md)

Binding rules: `john_guardrails.md`. Folder map: `structure.md`. Business scope: `product.md`.
Status key: [ ] todo | [x] done | [?] needs steward input | [ON HOLD] paused, no work until steward gives rules

## 0. Security standard and hard constraints (steward, 22 Nov 2026)

### 0.1 Security standard
- OWASP ASVS Level 2 is MANDATORY for: the Steward and Compliance web portals, the printer and client web apps, the Supabase backend (database, RPC functions, RLS, Storage, Edge Functions), and the PDF renderer (DigitalOcean Frankfurt FRA1 droplet, `render.fivetwo.co.za`).
- OWASP MASVS Level 2 is MANDATORY for: the advisor iPad app and the client iOS and Android apps.
- A requirement that cannot be met is recorded with its reason and marked [?] for a steward decision. None is waived silently.

### 0.2 Authentication ("I am who I am")
- MUST: every protected screen, API call, Edge Function and document download verifies an active Supabase Auth JWT session on the server before it returns any data.
- MUST: the locked sign-in design (sections 3 and 10.1): a passkey or the device biometric lock for advisors, Steward and Compliance; a password of 12 or more characters, with the safeguards in section 10.1, only for a client who has no passkey. No authenticator app is required for clients (steward decision, 15 Nov 2026).
- Advisor authenticator app, OPTIONAL (steward decision, 22 Nov 2026): the primary advisor flow stays biometric lock or passkey plus the 5-minute inactivity logout. Supabase TOTP MFA (the `aal2` assurance level, authenticator-app codes) is built as an optional feature behind the flag `ENABLE_ADVISOR_TOTP_MFA`, which is `false` by default. The steward enables it or leaves it off at launch. When the flag is on, advisor sign-in requires `aal2`. Client sign-in never uses it. The flag is not built yet. Before building it, verify on Supabase's docs that TOTP MFA is available on the current plan. [?]
- MUST: the iPad biometric lock applies on every launch and every return to the app (section 4). The inactivity logout is 5 minutes for the advisor and client apps and 15 minutes for the Steward and Compliance web portals.
- MUST NEVER: trust client-side state, a stored flag, a URL parameter or a form field as proof of identity or of role.
- MUST: private files (client documents, FICA files, signed documents, withdrawal proofs) are reached ONLY through a short-lived signed URL issued to the authenticated user who is allowed to see that file.
- MUST NEVER: expose a public bucket or a permanent file link.

### 0.3 Authorisation (role-based access control)
- Top-level roles are exactly three: Steward, Advisor and Client. The Steward is the top role (the steward).
- Compliance and printer logins are restricted accounts that only the Steward creates. They are not top-level roles. Each has only the view or task limits in product.md section 1 and section 10 of this file. Steward confirmed (22 Nov 2026).
- Printer portal layout (22 Nov 2026): the printer uses an iPad (A16 model), so the printer screens are tablet-first, with every control at least 44 pt.
- MUST: every table, view, RPC function, Edge Function and Storage bucket enforces role boundaries in Supabase through RLS and function checks. Default is deny. Advisors read and write only their own assigned clients. Clients read only their own records. Compliance reads only masked views. The printer reads only print tasks.
- MUST: every Edge Function checks the caller's role itself. It never relies on the app having checked it first.
- MUST: every Flutter route guard checks the user's role before a screen is built and sends the user to sign-in when there is no valid session.
- MUST NEVER: treat a hidden button, route or menu as a security boundary. Every hidden action is also refused by the database or the function.

### 0.4 Free pre-launch security gate (before any real client data or real-data pilot)
The gate is Phase 9 in section 8. No real client data enters the system and no pilot with real data starts until every item below passes. Any high-risk finding blocks the gate until it is fixed and retested.
- R0 item 1, automated scans (all free):
  - OWASP ZAP scan (open-source) against every web and API endpoint, covering the portals, the client web app and the Edge Functions. [?] Confirm the exact ZAP scan mode and the test environment before the first run.
  - Supabase Security Advisor checks, reviewed for RLS, views and auth rules across all tables.
  - Dependency scans (local, before this gate passes): Google's `osv-scanner` (free, open source) against `app/pubspec.lock` for the Flutter app, and against the lockfiles of the web and Edge Function packages. `npm audit` also covers the npm packages. The `dart pub outdated` check is run as well, for upgrade visibility.
  - Secret scan over the repository and the history.
- R0 item 2, cross-tenant and session tests (automated, run in the existing database test suite and in the app tests):
  - Advisor A cannot read or write Advisor B's clients, documents, signed-PDF links or tasks.
  - A Client cannot open an Advisor route or another Client's records.
  - An expired, missing or unauthenticated session is rejected by every protected screen, API call, Edge Function and document download.
  - Every private file is reachable only through a short-lived signed URL for the authorised user.
- CI stays local-first until GitHub Actions monthly minutes reset on 1 December 2026. Until then, the scans run locally before every push, and CI runs only the checks it already runs. After 1 December 2026, the scans are added to CI at no cost.
- The paid independent third-party penetration test is NOT part of the gate. It is deferred to a post-launch revenue milestone: onboarding beyond the initial pilot advisors. Its cost is decided by the steward under the cost transparency rule (john_guardrails.md 5.1). No vendor price is assumed here.

## 1. Locked decisions (steward, written)
- FRONTEND (steward, 15 Nov 2026, replaces FlutterFlow): ONE Flutter (Dart) codebase in `app/`, built and released by GitHub Actions, written by John. FlutterFlow is no longer used. The frontend stays a thin display layer; every rule runs in Supabase.
  - Advisor app: iPad ONLY (iOS build restricted to iPad). Distributed through TestFlight, then the App Store.
  - Client app: iPhone, Android and web (computer/laptop browser) from the same codebase.
  - Steward portal: web only (MacBook browser). Compliance portal: web only (any laptop browser).
  - Web hosting: Cloudflare Pages (free tier allows commercial use). Vercel Hobby is NOT allowed (its own terms limit Hobby to non-commercial use; commercial use needs a paid plan). Steward's choice of "Cloudflare Pages or Vercel" is settled as Cloudflare Pages unless he approves a Vercel paid plan (cost transparency rule 5.1).
  - Weak point, stated honestly: Flutter web is heavier and less polished than a web-native framework for text-heavy admin screens. If the Steward/Compliance portals feel slow in the pilot, only those two portals move to a web framework (React); the apps stay Flutter. This is the steward's decision, taken only after the pilot.
  - Approved costs (steward, 15 Nov 2026): Apple Developer $99/yr, Google Play $25 once, Supabase Pro about $25/month once real client data is loaded. GitHub Actions Free plan: 2,000 Linux minutes/month; macOS minutes cost far more of the allowance (about 10x), so iOS builds run only when needed. Confirm the current rates before the first iOS build.
- Supabase = all business logic, validation, RLS, encryption, reconciliation. Region: EU (Ireland), because South Africa was not offered. Steward confirmed the cross-border position with their attorney; no further action.
- Make.com = peripheral only (email/SMS/WhatsApp routing) plus the single OCR flag job in 5.3.
- PDF render server (22 Nov 2026): DigitalOcean Frankfurt (FRA1, EU) droplet at `render.fivetwo.co.za`. FRA1 is the only region. The AMS3 option was withdrawn and is not used.
  - LIVE (steward, 26 Nov 2026): the encrypted (HTTPS) Frankfurt renderer answers at `https://render.fivetwo.co.za`. `assemble_pdf` calls `https://render.fivetwo.co.za/render` with signed requests (`RENDER_URL`, `RENDER_SECRET`; docs/supabase-setup.md).
  - DNS-ONLY (steward, 26 Nov 2026): the Cloudflare record for `render.fivetwo.co.za` is DNS-only (grey cloud). TLS runs directly from the Edge Function to Caddy on the FRA1 droplet; Cloudflare does not proxy, decrypt or see render requests or PDFs. Keep it DNS-only: proxying would make Cloudflare a processor of client data.
  - LIVE (27 Nov 2026): the pure Dart renderer in `services/pdf-renderer-dart/` (no second runtime, no browser) runs on the Frankfurt droplet from image `sha-d367e64`, built by `.github/workflows/pdf-renderer-image.yml`. Phase B is merged (PR #93). The earlier service was removed from the repository in PR #94, and its container and image were purged from the droplet.
- Web hosting confirmed (steward, 26 Nov 2026): the live Flutter web apps are hosted on Cloudflare Pages, behind Cloudflare DNS and SSL (Full (Strict)), on the existing portal subdomains: `steward.fivetwo.co.za`, `compliance.fivetwo.co.za`, `printer.fivetwo.co.za`, `client.fivetwo.co.za` and `wealthadvisor.fivetwo.co.za` (Cloudflare Pages projects in `.github/workflows/web-deploy.yml`).
- Backup runs at 03:00 South Africa time (= 01:00 UTC) every night, from the DigitalOcean EU droplet, to a Proton Drive business account. Decided 19 Nov 2026; details in section 7.
- Advisors own their iPads. No company device management (MDM) is required.
- Signing: a fresh, live signature drawn at EVERY signature point (finger or Apple Pencil both fine). No typed, picked, saved or copied signatures. The server rejects a document if two signature points carry identical stroke data.
- Every document sent to a client is protected with the client's ID number (passport number for passport clients).
- No real ID numbers until launch: all development uses made-up test data only.
- CSV providers are not yet engaged: build the framework only (section 6).
- Offline rules (steward): new onboarding drafts and "downloaded" clients stay usable for up to 5 days, normally 2 clients (husband and wife). Existing clients are READ-ONLY offline. Steward and Compliance web logout: 15 minutes.
- Supabase is connected through the GitHub integration: what is pushed to main is applied automatically. Work happens on a branch, GitHub Actions runs the security tests, then it is merged to main.
- Approved in writing by steward: the fixes to 00001_initial_schema.sql and setup_sftp.sh listed in docs/review-and-open-questions.md (parts A and B). They are applied at the start of Phase 1, not before.
- BRAND AND VALUES, PERMANENT (steward, 20 Nov 2026): never use the number of the beast (three sixes in a row, written as one number, with a decimal point, with spaces or in any other form, for example as a measurement, a gap, a width, a colour value, an ID, a phone number, a price, a version or a test value), or any other number, symbol or reference associated with satanism, anywhere in the codebase, CSS, tests, sample and test data, file names or documentation. When a calculation produces such a value, change the design value or the sample data so that it does not appear (for example, round the value, or choose another gap or another made-up number). This rule is written without the forbidden values so that this file does not break it. Applies to John and to every agent working in this repository.

## 2. Architecture rules
- [ ] Flutter screens only display data and send input; every rule runs in Supabase (RPC functions, triggers, RLS, Edge Functions).
- [ ] Client-side code beyond display is allowed only for device features (camera compression, biometrics, signature capture, local offline storage) and hint-only validation (e.g. validateSouthAfricanID; the server repeats the rule). No business rules.
- [ ] Supabase is reached only through the official `supabase_flutter` package. No secret keys in the app; only the public anon key.
- [ ] Each screen reads from one Supabase view or RPC. No chains of client-side steps.

## 3. Security and data protection
- [ ] RLS on every table; default deny; automated tests prove advisor A cannot read advisor B.
- [ ] Roles in a separate roles table; nobody can change their own role.
- [ ] Encrypt ALL sensitive fields (steward instruction): SA ID, passport number, bank account number, branch code, bank confirmation path, phone, email, date of birth, address, policy/investment account numbers, signature images. Encryption runs inside Supabase functions using keys held in Supabase Vault, never in the app or in code.
- [ ] Keyed-hash search columns (blind index) so records can be found and duplicates detected without decrypting.
- [ ] Compliance officer reads only through masked views; base tables are not granted to the compliance role.
- [ ] Audit log: who viewed/changed/downloaded what, and when. Append-only.
- [ ] Private Storage buckets only; short-lived signed links; server-side size limit 400KB for images.
- [ ] Records are never hard-deleted (archive flag); retention period to be confirmed with the compliance officer.
  - EXCEPTION (steward, 18 Nov 2026): before submission, a signature on a draft client is hard-deleted when the data it covers changes, with its frozen copy. A keyed hash of each drawing is kept (no drawing, no personal data) so the drawing cannot be reused. After submission nothing is deleted (migration 00046).
- [ ] (SUPERSEDED in part by section 10 below: the e-mail-code fallback and the recovery book for clients are replaced) LOGIN DESIGN FOR EVERY USER (steward, 15 Nov 2026: no authenticator apps; the human must be verified; clients are often retirees). Applies to advisor, steward, compliance, printer and client.
  - Path A (preferred): PASSKEY. The device's own face or fingerprint (Face ID, Touch ID, Android fingerprint, Windows Hello) unlocks a key stored on that device. One step, and it proves possession of the device plus the person's biometric. Created at first sign-in from the invite link.
  - Path B (fallback, no passkey on the device): password (minimum 12 characters) + a 6-digit e-mail code valid 10 minutes. Second-factor weakness: anyone who controls the e-mail account can also pass this step, so the user must secure the mailbox. Shown to the steward as a known limit.
  - Recovery book: at enrolment the system shows 10 one-time recovery codes ONCE. The user writes them in the book and keeps it safe. Each code works once. Only a hash is stored in the database. Supabase has no recovery codes, so this is built by John (heavy model).
  - Reset when a device or code is lost: the Steward resets the login (the steward is Steward), and the person re-enrols. Nobody else can reset it.
  - Technical checks before the build: Supabase first-factor passkey support must be confirmed (it is documented, but the Swift reference marks WebAuthn as experimental). If it is not stable, Path A becomes a later step and Path B carries the launch.
  - Not used: SMS/WhatsApp codes (per-message cost, SIM-swap risk) and authenticator apps for clients (steward decision). Advisors: see the optional TOTP flag in section 0.2 (22 Nov 2026).
- [ ] Printer login: own login at printer.fivetwo.co.za (steward, 15 Nov 2026). The printer bookmarks the URL and signs in with his own e-mail and the login design above. Nobody else signs in for him. For now, only the Steward portal creates the printer's login; a separate way to create it is set up later.

## 4. Device security (advisor-owned iPads)
- [ ] Biometric (FaceID/TouchID) required on every launch and every return to the app. Not available, not enrolled, or failed = no access, saved session erased.
- [ ] Advisor and client apps: 5 minutes of inactivity = automatic logout.
- [x] Steward and Compliance web portals: 15 minutes of inactivity (steward approved).
- [ ] Device registration: each advisor's iPad is registered on first login and the Steward approves it. A login from an unregistered device is refused.
- [ ] Audit evidence for the steward: log of every biometric unlock, device registrations, and a signed advisor policy confirming they are the only person enrolled in the iPad's biometrics.
- [?] Limits to state honestly: iOS can confirm biometrics are available and passed, but cannot tell WHOSE face or finger it was, or detect "physically broken" separately from "unavailable".
- [?] iPad-only: restrict the iOS build to iPad (Xcode target device family) AND add a startup device check. Prove in the Phase 1A spike on a real iPad and iPhone that an iPhone cannot install or open the Advisor app.

## 5. Document, signing and fraud checks
- [ ] Signature capture: a new live drawing at every signature point (finger or Pencil), one per legal clause (Nodes A to E), stored as stroke data with timestamp and page. No reuse, no stored signature, never one global sign-off.
- [ ] PDF assembly in a Supabase Edge Function from fixed branded template pages; text auto-shrinks to its box; conditional logic decides pages; final PDF gets a tamper-evident fingerprint.
- [x] Outgoing PDFs are encrypted with the client's ID number (passport number for passport clients) as the opening password. Steward: this is the SA financial-industry standard; no second step. The ID number is never written in the email body.
- [ ] Email delivery of the welcome pack to client and printer person; sent from our backend, not stored in Make.com.
- [ ] Conditional document logic and field lists: built from page-by-page session with steward.

### 5.3 The Background Prison Shield (OCR routing, steward-approved)
Route: advisor submits -> Supabase writes a job -> Make.com background scenario fetches the image(s) over a short-lived signed link -> sends them to a vision-model API (OpenAI GPT-4o Vision or a current Claude model) -> compares extracted text with the Supabase record -> writes ONE true/false flag + a short reason to Supabase -> scenario ends.
Rules:
- [ ] No third-party compliance platform and no standalone OCR provider.
- [ ] Images are held in memory only: no file module that stores the image in Make.com, no copy saved anywhere else.
- [ ] Make.com scenario setting "data is confidential" ON and execution-data storage OFF, so no document content stays in run logs.
- [ ] Make.com writes only through one narrow Supabase function that accepts a job id and a flag. It cannot read or change anything else.
- [ ] Only the minimum fields (name, ID number, address) are sent for comparison; the answer returned to Supabase is the flag, not the document text.
- [ ] Signed zero-data-retention terms with the AI provider (their normal API settings are not automatically zero retention; this needs to be requested/confirmed in their account) and a data processing agreement with Make.com.
- [?] Honest limits for the steward: the image does leave our servers to reach the AI provider, so "no data on external servers" can only be met by contract (zero retention), not by technology. "Wiped the split second" is a design goal we cannot independently prove. Test data only until these agreements are signed.
- [ ] Failure = flag set to "review needed", never silently passed.
- [ ] Red flag on Steward dashboard and notification to the advisor.

## 6. CSV intake framework (no providers yet)
- [ ] Provider table (7 for now; more can be added), file-format profile per provider (column mapping stored as data, not code).
- [ ] Staging table for raw rows; validation step; then move to holdings tables; every import batch recorded.
- [ ] Failed or unknown-format files are quarantined and the Steward is notified; nothing is guessed.
- [ ] SFTP Droplet: apply approved fixes (keys path, no stray home folders, sshd config test before restart, per-institution private group, firewall, brute-force blocking, automatic security updates).
- [ ] Hand-over from Droplet to Supabase by our own job (not Make.com); encrypted archive kept for a defined period.
- [?] Confirm the 7 institution names when engaged.

## 7. Backup, recovery and capacity early-warning (03:00 SAST / 01:00 UTC)
Decided by steward, 19 Nov 2026. STATUS: specification only, not built. Open points are marked [?].

### 7.1 Destination, runner and encryption
- [ ] Offsite destination: a dedicated business Proton Drive account (Swiss jurisdiction, zero-knowledge end-to-end encryption), owned by the steward.
- [ ] Plan: start on the 5 GB Free tier, then move to Proton Drive Plus (200 GB) before the 75% alert fires (7.2). At 3 MB per client, 5 GB holds about 1,500 clients and 200 GB holds about 30,000 clients (about 90 GB of client files).
- [ ] Check before relying on the Free tier: a new account starts with 2 GB and gets the other 3 GB only after completing three setup tasks within 30 days (source: dedigger.com, Nov 2026). Confirm the full 5 GB is in place.
- [ ] Runner: the DigitalOcean EU droplet, not GitHub Actions (this saves Actions minutes). The runner must not depend on Supabase.
- [ ] Encryption before upload: GPG with AES-256, key held only by the steward.
- [ ] Upload tool: [?] not chosen. rclone's Proton Drive backend is marked beta, and its 2026 issue reports include failed uploads and folders it cannot resolve. A Proton Drive CLI reportedly appeared in June 2026, which is unverified. Run a short spike on a test bundle before the Phase 7 build.

### 7.2 What is backed up and how long it is kept
- [ ] Database: compressed pg_dump, 30 daily snapshots.
- [ ] Source code: mirror of the GitHub repository, 30 daily snapshots, and a second code host (see below).
- [ ] Client files (`signed-documents`, FICA uploads, withdrawal proofs): incremental sync only. Nightly full copies would multiply about 90 to 100 GB at 30,000 clients.
- [ ] Edge Functions and migrations: kept in the repository, so they are in the code mirror.
- [ ] Retention for client files: [?] the compliance officer sets the period. Records are never hard-deleted (section 3), so this period applies to the backup copies as well.
- [ ] Source code mirrored to a second code host.
- [ ] Success or failure message to the steward every night.

### 7.3 Capacity and health early-warning (built into the Phase 7 nightly script)
Rule: alert at 75% of any limit, before anything fails. Alerts go by e-mail to the steward's private operations address. That address is stored as a secret, not in this repository. Each alert gives the resource, current percentage, limit and date.
- [ ] Proton Drive footprint: alert at 75% of the active quota (3.75 GB on Free, 150 GB on Plus). Upgrade to Plus when it fires.
- [ ] Render droplet (`render.fivetwo.co.za`): alert at 75% on RAM, swap, disk, PDF queue depth or render latency. Resize one size up (`$8` → `$16` → `$32` is the steward's plan; confirm the current DigitalOcean plan names and prices before resizing).
- [ ] Supabase: check `pg_database_size` and total Storage bucket usage daily. Alert at 75% of the active plan limit (confirm current limits on Supabase's pricing page).
- [ ] Backup health: immediate alert on any backup failure, checksum mismatch, or missed 03:00 SAST run.
- [ ] [?] Who watches the watcher: if the droplet is down, it cannot send a "missed run" alert. An outside heartbeat check is needed, for example a Supabase pg_cron job that looks for last night's success message.

### 7.4 Recovery
- [ ] Restore rehearsal onto a different provider before launch, repeated every quarter.

### 7.5 Open points for the steward
1. Upload tool: confirm the spike result before choosing a tool (7.1).
2. Key recovery: if the GPG key is lost, the backups cannot be read. Decide where a sealed copy of the key is kept (same route as the succession file, section 3 and docs/succession.md).
3. Same droplet or separate: if the render service and the backup runner share one droplet, a 03:00 backup competes with PDF rendering for RAM and disk, and can trigger the 75% alerts. A separate droplet is recommended. Steward decides.
4. Compliance: Proton Drive will hold client records, so it is a third-party record keeper. Add it to the FIC and RMCP third-party list (docs/rmcp-requirements.md).
5. Retention period for client files in backups (7.2).

## 8. Phases (build order, logical sequence only; no dates or working-day estimates)
- [x] Phase 0: stack decided: Flutter, see section 1.
- [ ] Phase 1A: device-feature spikes on test data, proven in the Flutter app and on a real iPad: (1) fresh live signature each time with duplicate check, (2) biometric hard-lock and session purge, (3) image compression under 400KB, (4) offline save and later sync of an encrypted draft, (5) 5-minute inactivity logout (advisor and client apps). A failed spike stops the build for a steward decision. Current progress: session-handover.md.
- [ ] Phase 1B: apply approved database and SFTP fixes (`server/setup_sftp.sh`, section 6); roles, RLS, encryption, masked views, audit log, tests.
- [ ] Phase 2: advisor login, device registration, home screen.
- [ ] Phase 3: onboarding forms, validation (server-side), storage, compression.
- [ ] Phase 4: document pipeline and signatures (after page-by-page session).
- [ ] Phase 5: Steward and Compliance portals; Client portal; EN/AF.
- [ ] Phase 6: CSV framework live with first provider; withdrawals; invoices.
- [ ] Phase 7: backups live (section 7), capacity and health alerts live, restore rehearsal. Backups must be live before real data.
- [ ] Phase 8: iPad device tests and fixes (real iPads, test data only).
- [ ] Phase 9: free pre-launch security gate (section 0.4). Must pass before Phase 10.
- [ ] Phase 10: data move from Airtable and Jotform (first real client data).
- [ ] Phase 11: pilot on TestFlight with 2-3 advisors (real data).
- [ ] Phase 12: App Store preparation.
- [ ] Phase 13: launch. After launch, at a revenue milestone (onboarding beyond the initial pilot advisors): the paid third-party penetration test (section 0.4).
- [ON HOLD] Kanban pipeline and Section 14/37/50 transfer tracks (Blueprint 13.8).

## 9. Before the paid launch (steward note, 15 Nov 2026)
- [ ] TURN ON "Prevent use of leaked passwords" (Supabase Authentication settings). It needs the Supabase PRO plan. The steward got the error "available on Pro Plans and up" on 16 Nov 2026, so it is OFF for now. Turn it on the day the Pro plan is bought. Until then, the 12-character minimum is the only password check.
Do these when the paid version is ready to launch, not before:
- Buy or connect the custom domain (.co.za or .com) on Cloudflare under Domains / Websites, then "+ Add a domain".
- Once the domain is connected, the Cloudflare menus AI Crawl Control, SSL/TLS (set to Full (Strict)), Always Use HTTPS and WAF Firewall appear in the left sidebar. Lock them down then (about 2 minutes).
- Menu names are the steward's description; check them on the day, as Cloudflare may rename them.

## 10. Login design v2 and client withdrawals (steward, 15 Nov 2026). STATUS: DECIDED, NOT BUILT. Open points marked [?].
### 10.1 Sign-in
- Path A, PASSKEY (Face ID, Touch ID, Android fingerprint, Windows Hello): the primary login for everyone. Approved.
- Path B, password of 12 or more characters, for a CLIENT without a passkey. DECIDED (steward, 15 Nov 2026, on John's recommendation): a normal sign-in is password plus a 6-digit e-mail code valid 10 minutes (Path B, section 3; aligned by the steward on 26 Nov 2026). Safeguards: lock after 5 failed attempts, a breached-password check (Supabase "leaked password protection", may need the Pro plan), an e-mail NOTICE (not a code) on a sign-in from a new device, and the withdrawal rules in 10.4. The advisor sets up the client's passkey in person on the client's own phone at onboarding; that is the main way retirees get onto passkeys.
- STAFF (advisor, steward, compliance, printer): a passkey is mandatory; password-only is for clients only. (John's default; the steward may change it.)
- No authenticator apps. No SMS codes. E-mail codes are used at client sign-in (Path B), never for password resets.
### 10.2 Client "Forgot password / Lost device" (live ID selfie reset)
1. On the current or new device the client taps "Forgot Password / Lost Device" and takes a LIVE camera photo holding their SA ID next to their face. Gallery uploads are disabled (the camera is opened directly; the capture time is set by the server, not the device).
2. Submitting binds a temporary session token to that requesting device only.
3. The client's assigned Advisor compares the live selfie with the verified ID photo on file and presses Approve. Approval never gives the Advisor a password or code. It only opens the "Set new password / Register passkey" screen on that exact device for 15 minutes.
4. Every approved reset goes in the audit trail and into the Compliance Officer's spot-check queue (flagged especially for clients aged 65 and over).
- Password reset and lost-device recovery are allowed ONLY in the iOS and Android apps (steward, 15 Nov 2026), where the app opens the camera directly. The web cannot enforce a live camera, so the reset button is not offered there. DECIDED (steward, 15 Nov 2026): every client is expected to have a smartphone. If a client cannot complete a reset in the app, the Steward handles it by hand in the Steward portal (to be replaced by a better route later).
- Recovery codes: NO printed recovery book for clients (on hold). Steward and Compliance Officer accounts get a 10-code emergency recovery sheet (one-time codes, only a hash stored).
- Steward and Compliance resets: through the Steward portal for now.
- Honest limits, to be shown to the steward before launch: (a) a live photo cannot be proven genuine by software alone (a skilled attacker can feed a fake image into a camera); (b) resets only work in the phone apps (see above), because a browser cannot fully block gallery files; (c) the approving Advisor is also the person who processes the client's withdrawals, so there is no second pair of eyes unless we add one (see 10.4).
### 10.3 Break-Glass Steward Succession (generic; NO personal details of any successor are stored in the repository)
- Trigger: a successor presents the break-glass code. Nothing is granted yet.
- 24-HOUR HOLD before any access. At the moment of the trigger the system at once sends an urgent alert to the Steward's e-mail AND to the Compliance Officer's e-mail, and shows a prominent "VETO / CANCEL SUCCESSION" alert in the Steward Portal. DECIDED (steward, 15 Nov 2026): alerts go by E-MAIL to the Steward and to the Compliance Officer, plus the Steward portal. No SMS, no WhatsApp, no phone push (the steward uses the Steward portal on his MacBook only, never on his iPhone). John's note: e-mail is easier to miss, so mark the sender as a VIP in the phone's mail app. The alert text contains no client data. Optional later: a second e-mail address of the steward's own choice.
- The trigger NEVER logs the Steward out of an active session.
- A veto, at any time in the 24 hours or the following 30 days, cancels the takeover at once and invalidates that break-glass code.
- After 24 hours without a veto, the successor account becomes active while the 30-day veto window stays open.
- On day 31 without a veto the takeover becomes permanent and irreversible. The old Steward login and credentials are revoked automatically, so a thief with the old laptop can never veto or access the system.
- No Compliance Officer sign-off is required.
- Where the successor's details live: entered in the Steward portal into the database (encrypted), never in a file in the repository.
- DECIDED: an Steward sign-in is NOT a veto; only pressing VETO counts. No decision pop-up (people tend to agree with the first thing they see). Instead, while a takeover is pending, signing in as Steward goes straight to the Tasks screen, where the succession alert sits at the top and pulses in red. Slow pulse, not fast flashing (accessibility). The VETO button is on that alert.
- DECIDED (steward): ONE break-glass code. The steward's reasoning: while he is alive and can see the alert he can veto, and nobody gets in during the 24-hour hold. John's note: the veto protects only while the Steward is alive and reachable; if he is not, the only protection is the secrecy of the code, so keep it where only the successor and the attorney can reach it.
- Legal limit: a login handover is not legal authority. The attorney must confirm the legal route (see docs/succession.md).
### 10.4 Client withdrawal request
- Rule A: only the Client login can submit "Request Withdrawal" in the Client Portal. Advisors cannot submit one on a client's behalf. EXCEPTION (steward, 17 Nov 2026): the advisor-initiated manual withdrawal with mandatory proof, see 10.11.
- Rule B: step-up check before it goes to the Advisor's Action Queue: passkey (Face ID or Touch ID) or re-entering the 12+ character password.
- Rule C: every request and every advisor completion is logged in an append-only audit trail (time, amount, policy, device). Large or unusual withdrawals go to the Compliance Officer's spot-check queue.
- DECIDED (steward, 15 Nov 2026): (1) payout only to the bank account on file: NOT our rule to build; the investment platforms never pay third parties and check banking-detail changes directly with the banks through Hyphen; (2) after any password or device reset, withdrawal requests are held for 48 hours (BUILT BY US); (3) before completing, the advisor phones the client on the number on file (a checklist step in the advisor's Action Queue). (4) OWNER OVERRIDE (steward, 15 Nov 2026): only the Steward may release the 48-hour hold early for an urgent case (for example a stolen phone or car), in the Steward portal, with a mandatory written reason. John's conditions: the Steward first confirms who the client is by a route that does NOT depend on the stolen phone (in person with ID, or a call to a second number on file); every override is logged in the append-only audit trail and goes into the Compliance Officer's spot-check queue; the Advisor cannot override.
### 10.5 Printer
- Own login at printer.fivetwo.co.za, confirmed. Created from the Steward portal for now.

### 10.6 BUILD STATUS (16 Nov 2026, branch session-8-login-withdrawal-succession; GREEN in GitHub Actions: 800 database tests, 42+ Flutter tests, analyser clean, all web apps compile)
BUILT (database 00030-00032 + Flutter):
- Client role and login link (advisor invites a client's e-mail; the client creates a login in the app; the role is only granted to an invited e-mail).
- Live-ID-photo reset: Edge Function `login-reset` (request / status / complete), `request_login_reset`, `decide_login_reset` (advisor or Steward approves only after confirming the photo matches), 15-minute window, token bound to the requesting phone (only a hash stored), all old sessions ended, 3 requests a day per client, same answer for non-clients. Phone apps only (the web build shows "use the app").
- Client withdrawal request: only the client login; step-up read from the sign-in method and time in the login token (passkey or password within 5 minutes; an e-mail link does not count); 48-hour hold after any reset; flagged when large (setting `large_withdrawal_amount`, default R500 000: FOUNDER TO CONFIRM) or within 7 days of a reset; advisor must tick "phoned the client"; Steward-only early release with a written reason; request can never be changed or deleted; audit trail with amount, last 4 of the policy, device.
- Compliance spot-check queue (every approved reset, flagged and released withdrawals) in the compliance and Steward portals.
- Break-Glass succession (24-hour hold, e-mail alerts to Steward and compliance officer, pulsing alert on the Steward's first (Tasks) tab with a VETO button, veto at any time in 30 days, permanent on day 31 with the old Steward login banned), brute-force lock (5 wrong codes = 1 hour). The successor signs in to the Steward portal with a plain login and sees only the code box.
- 10 emergency recovery codes for Steward and compliance officer (hashes only). The codes are generated and verified in the database; the SIGN-IN flow that accepts them is NOT built.
- Printer portal app (own login, task list, Printed / Sent with courier reference).
NOT BUILT / OPEN:
- PASSKEY SIGN-IN. Supabase Auth passkeys are BETA (dashboard: Authentication > Passkeys). Needs, in this order: (1) the Apple Developer account (associated-domain entitlement) and Google Play account; (2) a relying-party domain: proposal fivetwo.co.za (a bare domain; the apps and portals are on its sub-domains); (3) the steward hosts two small files on that domain (iOS apple-app-site-association, Android assetlinks.json) through Afrihost or Cloudflare; (4) the Flutter `passkeys` package as the platform prompt plus supabase_flutter `auth.passkey` (startRegistration / startAuthentication / verifyAuthentication); (5) real-device test. The name Supabase puts in the token for a passkey sign-in must be checked on the first real test (request_withdrawal accepts 'webauthn' and 'passkey'). Until then every login is password-only; the steward's rule (passkey mandatory for staff) CANNOT be enforced yet.
- 2FA for staff and e-mail code are NOT in use (steward decision); the Steward/compliance sign-in is password only until passkeys exist. Stated plainly: this is weaker than the steward's target.
- Sign-in with an emergency recovery code: BUILT 16 Nov 2026, see 10.9.
- Steward portal creating the printer's login (the Steward adds the printer by the invite path of 00002 for now).
- Client invite sends no e-mail itself: the advisor tells the client to create the login with the invited e-mail.
- Client app has no onboarding or documents screens yet.
LIMITS, stated plainly:
- A live photo cannot be proven genuine by software; the advisor's eyes are the check. The camera-only capture is enforced by the phone app only.
- During the 30-day veto window the successor holds Steward rights and could try to act against the veto (for example create or disable logins). The functions were not audited for this; do not rely on it as a control.
- Succession timing is checked every 5 minutes (pg_cron) and whenever someone calls succession_status; if pg_cron is missing, activation waits for the next call.
- Reset sessions: deleting auth.sessions is done in SQL (works in CI); confirm on the live project at the first real test.
DEPLOY STEPS FOR THE FOUNDER (none are possible from the sandbox):
1. Merge the pull request (migrations 00030-00032 deploy to Supabase automatically).
2. Deploy the function: `supabase functions deploy login-reset --no-verify-jwt` (uses the same SB_SECRET_KEY secret as send-emails).
3. Supabase dashboard > Authentication: allow new sign-ups, confirm e-mail required, minimum password length 12 (and leaked-password protection if the plan allows).
4. GitHub > Settings > Variables: SUPABASE_URL and SUPABASE_ANON_KEY (public anon key only), so the web apps deploy to Cloudflare Pages (projects wealthadvisor-steward, -compliance, -printer, -client). Then attach printer.fivetwo.co.za in Cloudflare Pages and add the DNS record at Afrihost.

### 10.7 Steward decisions round 5 (16 Nov 2026). Supersede 10.4 and 10.3 where they differ.
- WITHDRAWALS ONLY FROM THE MOBILE APP. The Client Portal on the web has no "Request Withdrawal" button. The database check (request_withdrawal) must also refuse a request that does not come from the phone app (the device label is not enough: a check on the app build is needed). CODE CHANGE, PENDING THE HEAVY MODEL.
- EARLY RELEASE OF A WITHDRAWAL HOLD (after a password or device reset): the advisor phones or messages the Steward to ask for approval. The Steward decides and releases the hold in the Steward portal with a written reason, as built. The advisor cannot release it.
- BREAK-GLASS: a WRONG CODE is never silently counted. There is NO one-hour lockout (remove the lock from trigger_succession). EVERY wrong attempt sends an alert to the Steward's e-mail and shows in the Steward portal, with the time and the number of wrong attempts. The attempt is logged in the audit trail. CODE CHANGE, PENDING THE HEAVY MODEL.
  John's note for the steward: a break-glass code is 47 random characters, so guessing it is not practical. The alert on every wrong attempt is the control that matters. Keep the code long; never shorten it.
- WITHDRAWAL LIMIT (large-withdrawal flag): R100 000 (was a guess of R500 000). CODE CHANGE: the default in migration 00031 changes, or the Steward sets it in the portal. PENDING THE HEAVY MODEL.
- TESTING MODE: the test settings and test data are fine for now. GO-LIVE CHECKLIST (add to section 9): set the R100 000 limit (confirm), the successor, the real Supabase keys, the function secret, the passkey setup, remove test users and test e-mails, turn on leaked-password protection.
- EMERGENCY RECOVERY CODES: what they are and who gets them. They are a LAST-RESORT way to sign in to ONE person's own Steward or Compliance login when the passkey or password cannot be used (for example a lost phone). Each person makes their own 10 codes in their own portal and prints them. They are NOT sent by e-mail, and they are NOT sent to Carl: the Compliance Officer makes his own codes for his own login. The sign-in screen that accepts a code is built (10.9).

### 10.8 Built 16 Nov 2026 (heavy model, migration 00034 (renumbered from 00033 because 00033 is the INN8 spelling fix on another branch), round 5 decisions)
- Withdrawals: phone app only (ios / android). The database refuses 'web' and records the platform. LIMIT: the platform is sent by the app; a browser could send it by hand. Real protection = app attestation (later).
- Break-glass: no lockout. Every wrong code = alert to every Steward's e-mail + Steward portal notification, numbered, and an audit-trail entry. Nothing is granted by a wrong code.
- Large-withdrawal limit: R100 000 (default and existing setting).
- Printer: the Steward invites the printer's e-mail (Steward Security tab); the printer creates his own password from the sign-in page.
- Deploys: .github/workflows/functions-deploy.yml deploys the Edge Functions on every merge to main, using GitHub secrets SUPABASE_ACCESS_TOKEN and SUPABASE_PROJECT_REF.
- GitHub Actions minutes (steward, 18 Nov 2026; 1,803 of 2,000 free minutes were used by 18 Nov): (1) Workflows run on `pull_request` into `main` and on `push` to `main` only, never on a push to another branch, so a change is tested once. (2) Database tests run only when `supabase/**` changes; Flutter checks only when `app/**` changes (plus `scripts/prepare_flutter_platforms.sh`, which the job runs). On a pull request Flutter runs `flutter analyze` and `flutter test`; the four `flutter build web` portal builds run only after a push to `main`. The forbidden-words check runs on every pull request. (3) BUNDLE COMMITS: do the work locally and push ONCE, when the task is ready for review, as one clean commit or a few logical ones. Do not push 4 or 5 small commits in a row, because every push to an open pull request starts a new run. Fix a failed run locally first, then push the fix once.
- CREDIT-SAVING RULES (steward, 19 Nov 2026, permanent):
  1. NEVER wait for CI. No `sleep` or polling loops after a push. Push once, open the pull request, and give the steward the pull request link. The steward checks GitHub himself. (A polling loop froze on a dropped connection and wasted credits.)
  2. BATCH closely related backend steps into ONE migration and ONE pull request, so context is read once and CI runs once.
  3. KEEP REPLIES SHORT and read only the exact files the current task needs.

## 11. Maintenance reminders
- [ ] Every quarter (1 Jan, 1 Apr, 1 Jul, 1 Oct): check the Supabase CLI releases. The Edge Functions deploy is pinned to CLI 3.2.0 in `.github/workflows/functions-deploy.yml`. To upgrade: read the CLI release notes, change the version on a branch, let the CI checks pass, then merge. The deploy runs on merge. Record the new version here.

### 10.9 Built 16 Nov 2026: sign-in with an emergency recovery code (migration 00036, Edge Function `emergency-signin`)
- Steward and Compliance portals only (web). On the sign-in page, "Use an emergency code" swaps the password box for a code box. Advisor, client and printer apps do not have it.
- The database checks the code (`emergency_signin_user`, service key only): each code works once, only for its own person, only for a login with the role steward or compliance that is not switched off. Unknown e-mail, wrong role and wrong code all give the same answer, and the unknown-e-mail path does the same amount of work so it is not faster.
- If the code is right, the function asks Supabase Auth for a one-time sign-in token and the page signs in with it. Needs the function deployed (functions-deploy.yml does it on merge to main).
- EVERY successful use: portal alert and e-mail to every Steward, audit trail, with how many codes are left.
- EVERY wrong code for a real Steward or Compliance login: portal alert and audit trail each time (no lockout, as with the break-glass code). The e-mail goes at most once an hour per login, because the door is open to the internet and must not become a way to flood the Steward's mailbox. Attempts on e-mails that are not an Steward or Compliance login go only in the audit trail. JOHN'S CHOICE, steward to confirm.
- LIMITS, stated plainly: (a) a code that is accepted is used up even if Supabase Auth then fails to give a token (the person is told to use the next code); (b) there is no screen to set a new password after an emergency sign-in yet; the codes themselves are the way back in until then; (c) the Supabase one-time-token step (admin generateLink + verifyOTP) was written from the documentation and has NOT been tried on the live project: test it with a throw-away Steward login before relying on it; (d) the sign-in session it creates is not a passkey or password session, and withdrawals (client only) are unaffected.


### 10.10 Built 16 Nov 2026: login invitations only (migration 00038, Edge Function send-login-invite, sign-up closed)
- No public sign-up any more (john_guardrails.md 6.3). A client or the printer gets a login only from the invitation e-mail.
- Advisor: "Send login e-mail" in each client's row. The e-mail goes to the address on file (no client name in it). Sending again replaces the older link. The profile page does not exist yet; the button moves there when it does.
- Steward: "Invite printer" now sends the invitation e-mail too (before, the printer had to sign up himself).
- The invited person opens the link and chooses a password on the set-password page. Emergency-code sign-ins also go to that page (must_set_password flag). The password-reset link type is used internally, not the e-mail sign-in link type.
- The Edge Function checks the caller's login through the database (prepare_login_invite): advisor for own clients, Steward for any client and the printer; a client who already has a login gets no new invitation. Every send is in the audit trail.
- DEPLOY STEPS FOR THE FOUNDER (none are possible from the sandbox):
  1. Supabase dashboard > Authentication > Sign In / Up: turn OFF "Allow new users to sign up". The invitation e-mails still work with it off.
  2. Supabase dashboard > Authentication > URL configuration: set the Site URL to the client web address, and add the client and printer web addresses to the redirect allow-list. Without this, the link does not open the app.
  3. Supabase dashboard > Authentication > Email: the one-time link expiry is 1 hour by default. Set it to 24 hours (your choice; a longer time is less secure).
  4. Supabase > Edge Functions > Secrets: CLIENT_APP_URL = https://client.fivetwo.co.za (the client portal, Cloudflare Pages project wealthadvisor-client; also company_settings.client_portal_url, migration 00052) and PRINTER_APP_URL = https://printer.fivetwo.co.za.
  5. Merge to main deploys send-login-invite (JWT check on) and the updated emergency-signin.
- LIMITS: the e-mail is only as private as e-mail; the link works once, and it lasts as long as the expiry in step 3. The invitation is recorded before the e-mail is queued: if sending fails, the advisor presses "Send login e-mail" again.

### 10.11 Advisor-initiated (manual) withdrawal (steward, 17 Nov 2026). STATUS: written, tests in GitHub Actions (migration 00040, tests/database/21_*)
- Why: needed during the first rollout for assisted clients and in exceptional cases. It can be restricted or phased out later: the Steward has a switch (Steward portal, Manual withdrawals tab; company_settings.advisor_manual_withdrawals_enabled). Off = nobody can create one.
- Who: only the client's own advisor, from the Client Profile page ("Advisor-initiated withdrawal"). The Steward and Compliance cannot create one.
- Mandatory, enforced by the database (and by a table check, so no code path can skip it): (1) PROOF of the client's instruction: a photo or screenshot (JPEG, under 400 KB) or a PDF (up to 2 MB, all pages kept; migrations 00041 and 00043) of the written request, a signed letter or a signed withdrawal form. Stored in the private Supabase bucket `withdrawal-proofs` in the advisor's own folder, linked to the withdrawal. The Submit button stays off until a proof is attached. (2) A written reason of at least 10 characters. The same proof file cannot be used twice.
- Audit trail (append-only): `withdrawal_manual_initiated` with the advisor's user id (actor and `initiated_by`), time, reason, proof path, amount, last 4 digits of the policy. Completion is logged as for any withdrawal.
- Flag: every manual withdrawal is flagged "Advisor-Initiated (Manual Override)": spot-check queue (kind `withdrawal_manual`), the Steward is notified, the Steward's and the advisor's queue show a red chip, and the new Manual withdrawals tab (Steward and Compliance) lists them with who, why and the proof (opens in the app, link lasts 5 minutes). Compliance can open only proof files linked to a manual withdrawal; the Steward can open all.
- What is NOT skipped: the 48-hour hold after a login reset, the large-withdrawal flag (R100 000), the advisor's call-back to the client before completing, the unchangeable request. The client sees the withdrawal in his own list, marked "Entered by your advisor".
- DECIDED (steward, 17 Nov 2026): NO approval step by the Steward or another advisor; nothing was submitted by another party. The controls are the proof, the audit trail, the flag, the call-back and the Compliance spot check.
- LIMITS, stated plainly: (a) the advisor who starts it is also the person who completes it. (b) A photo or PDF cannot prove the client really wrote the letter. (c) A proof PDF over 2 MB is shrunk by turning each page into a compressed picture in a new PDF: the text is then part of the picture. A photo is under 400 KB (the app shrinks it; the database checks it). (d) The client is not told by e-mail, only in his own list. (e) PDFs use the packages file_picker (pinned to 10.3.8: later versions changed the API), url_launcher, printing, pdf and pdfrx (cuts pages out of a PDF).

## 12. Advisor portal: anniversaries, reminders and the Clients table (steward, 17 Nov 2026). STATUS: written, tests in GitHub Actions (migration 00039, tests/database/20_*)
- Client birthdays: ALREADY BUILT (00014, 00027): the daily job `wealthadvisor-daily` (pg_cron 02:00 UTC) runs private.run_daily_jobs, which refreshes the task lists; an advisor gets "Client birthday: <name> on <date>" 3 days ahead for each of his own clients (dismiss = gone for that year). What was missing: the advisor app did not show the task list. It now has a Reminders tab.
- Anniversary month: ONE field per client (table client_anniversaries), read and written through ONE function (set_client_anniversary_month) by BOTH the Anniversaries page (month drop-down in each row) and the Client Profile page. Default: exactly one living annuity (table client_living_annuities, recorded on the Client Profile page) = that policy's anniversary month. Several living annuities or none = the advisor chooses; a month chosen by hand is never changed by the default; "Use the living annuity month" goes back to the default.
- The review cycle: due date = the 1st of the anniversary month. Status per year: Pending, In progress, Completed. Completed asks for a confirmation, is final, goes in the audit trail (`anniversary_review_completed` with the next due date) and the next due date rolls to the same month next year (it also works across the year end). A review that was NOT completed does not roll by itself: it stays first and is marked Overdue.
- Reminder: on the advisor's task list from 2 months before the due month until the review is Completed (category `anniversary_review`, medium priority, title "Annual review: <name> (<Month Year>)", ", overdue" once the month is over).
- LOCKED ORDER: view advisor_anniversaries orders by due date (soonest first, clients without a month last); the app does not sort and the table has no sort headings.
- Clients table (view advisor_clients_table): sort by Last name (default A-Z), First names, Planned and Invested; search by name; filter by product. CORRECTED 17 Nov 2026 (migration 00041): the Risk Profiler amounts are COMMITMENTS ("Planned"), never shown as invested. "Invested" comes from the new table client_holdings (what the product providers' files show has arrived; written only by the provider-file import, which is NOT built yet, so it shows "-"). The client profile shows planned against invested per product (view client_investment_compare). The Risk Profiler values and everything calculated from them are unchanged.
- NAMES (corrected 17 Nov 2026): Client Onboarding captures first names, middle names (optional) and last name separately, as on the Jotform form. full_name is always first + middle + last. A split of one text (surname = last word plus prefixes such as van, van der, de la) is only a fallback for a caller that sends one text; the data move from Airtable must send the three parts. Spouse and beneficiaries also have first, middle and last name captured separately (migration 00042; the Jotform form had one box, a limitation this build removes). The people behind an entity (trustees, directors ...) have the three name parts too (migration 00043, save_related_person); the entity's own name stays ONE field (the registered name).
- UPLOAD RULES (steward, 17 Nov 2026; the exact text is in john_guardrails.md section 2.3): (1) the advisor is never blocked by a big file: up to 15 MB is accepted; (2) FICA documents are under 400 KB, photo and PDF: a PDF is stripped to page 1 (or the ticked pages), kept as the original when that is under 400 KB, otherwise shrunk, never refused; (3) the proof of a manual withdrawal is a photo under 400 KB or a PDF up to 2 MB, all pages kept, shrunk when bigger. Enforced by add_client_document (400 KB), the bucket fica-documents (400 KB), the bucket withdrawal-proofs (2 MB) and create_manual_withdrawal (photo under 400 KB), migrations 00042 and 00043. The FICA upload screens are not built yet; they call prepareFicaPdfFile (PDF) and compressUnderLimit (photo).

## 13. Branch pushes and pull requests (steward, 18 Nov 2026). STATUS: authorization recorded; enforcement note below
- PRE-AUTHORIZED BY THE FOUNDER: John may commit, push and open or update pull requests for branches named `feature/*`, `docs/*` and `fix/*` without asking each time. John may also run `gh api` reads and `gh run` checks to report the result of GitHub Actions.
- FOUNDER-ONLY, never done by John: merging a pull request, pushing to `main`, force pushes, and deleting a branch with `git branch -D`. The steward's merge rule stays (guardrail 5.2). Deleting a branch after the steward has merged it (`git branch -d`, and the remote branch) is part of the steward's document steps.
- John cannot change the permission files himself: the agent is denied writes to `.kiro/settings/permissions.yaml` and `.kiro/settings/permissions.json` (a hard rule that protects the trust boundary). The steward edits them.
- WHAT THE FOUNDER CAN SET (Kiro documentation, kiro.dev/docs/permissions): on Kiro Web the `permissions.yaml` model does not apply; Web runs in a cloud sandbox and asks before an action. The Web control is the "Approve for me" switch. The YAML below is for Kiro CLI or the IDE (user file `~/.kiro/settings/permissions.yaml`). In that format `deny` always beats `allow`, so the exclusions hold even when a wider allow rule matches.
- NOTE ON `gh pr create`: in the cloud sandbox the `gh pr` commands are GraphQL-backed and fail; John opens pull requests with `gh api repos/ChrisOos52/WealthAdvisor/pulls` (REST). The `gh pr` lines below are kept for the CLI and IDE.

```yaml
rules:
  - capability: shell
    effect: allow
    match:
      - "git status*"
      - "git diff*"
      - "git log*"
      - "git branch*"
      - "git checkout*"
      - "git fetch*"
      - "git pull*"
      - "git add*"
      - "git commit*"
      - "git push -u origin feature/*"
      - "git push origin feature/*"
      - "git push -u origin docs/*"
      - "git push origin docs/*"
      - "git push -u origin fix/*"
      - "git push origin fix/*"
      - "env -u GH_ENTERPRISE_TOKEN gh pr create*"
      - "env -u GH_ENTERPRISE_TOKEN gh pr edit*"
      - "env -u GH_ENTERPRISE_TOKEN gh pr checks*"
      - "env -u GH_ENTERPRISE_TOKEN gh api*"
    exclude:
      - "git branch -D*"
      - "git branch --delete --force*"
  - capability: shell
    effect: deny
    match:
      - "git push origin main*"
      - "git push -u origin main*"
      - "git push --force*"
      - "git push -f*"
      - "git merge*"
      - "gh pr merge*"
      - "env -u GH_ENTERPRISE_TOKEN gh pr merge*"
      - "git branch -D*"
      - "gh api *merge*"
      - "env -u GH_ENTERPRISE_TOKEN gh api *merge*"
      - "gh api * -X DELETE*"
      - "gh api * --method DELETE*"
      - "env -u GH_ENTERPRISE_TOKEN gh api * -X DELETE*"
      - "env -u GH_ENTERPRISE_TOKEN gh api * --method DELETE*"
```
- WHY THE EXTRA DENY LINES: the steward's list allows `gh api*`. A REST call to `.../pulls/N/merge` merges a pull request and a `DELETE` call removes a branch, so without these lines the allowed `gh api*` would undo the "merge is steward-only" rule. The deny lines close that. `git commit*` and `git checkout*` stay allowed; a commit on `main` cannot reach GitHub because pushing `main` is denied.
- LIMIT: shell patterns only see the start of a command, and `git push origin HEAD` or a `refspec` that names `main` is not caught by these patterns. John does not use them. Real protection of `main` is GitHub branch protection (require a pull request, no direct pushes), which the steward sets on GitHub under Settings > Branches.
- UPLOAD RULES (steward, 17 Nov 2026; the exact text is in john_guardrails.md section 2.3): (1) the advisor is never blocked by a big file: up to 15 MB is accepted; (2) FICA documents are under 400 KB, photo and PDF: a PDF is stripped to page 1 (or the ticked pages), kept as the original when that is under 400 KB, otherwise shrunk, never refused; (3) the proof of a manual withdrawal is a photo under 400 KB or a PDF up to 2 MB, all pages kept, shrunk when bigger. Enforced by add_client_document (400 KB), the bucket fica-documents (400 KB), the bucket withdrawal-proofs (2 MB) and create_manual_withdrawal (photo under 400 KB), migrations 00042 and 00043. The FICA upload screens (ID, proof of address, proof of banking) are written in app/lib/shell/fica_upload_views.dart (session 14, pull request #62); they call prepareFicaPdfFile (PDF) and compressUnderLimit (photo) through core/fica_prepare.dart. Migration 00044 (steward, 18 Nov 2026): the bank details are typed once, on the Client Personal Information steps, with an account holder, and not on the proof of banking step; a saved FICA file can be removed (marked, never deleted); "living with someone else" needs a declaration plus the other person's ID and proof of address, each seen in the original. Comparing the documents with the typed details happens after submission, with a compliance check on a mismatch (the Prison Shield, section 5.3, not built).
