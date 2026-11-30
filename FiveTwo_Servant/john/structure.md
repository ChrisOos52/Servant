# Wealth Advisor: Structure Checklist (structure.md)

Where everything lives for the Flutter + Supabase stack (FlutterFlow dropped 15 Nov 2026). Items are created only when their phase starts.

## 1. Repository folders
- [x] docs/guardrails/  product.md, tech.md, structure.md, john_guardrails.md
- [x] supabase/migrations/  00001 (approved for fix at Phase 1B), later files 00002+ only add
- [x] supabase/functions/  Edge Functions
- [x] supabase/tests/  security tests (RLS, masking, encryption)
- [x] server/  setup_sftp.sh; server/backup/ nightly backup job
- [x] docs/  review-and-open-questions.md
- [x] app/  ONE Flutter project (proposed layout, created when Phase 1A starts):
  - [x] app/lib/core/validateSouthAfricanID.dart  (moved from flutterflow/, content unchanged except the path comment)
  - [ ] app/lib/core/  shared code: Supabase client, language (EN/AF), theme, device-feature wrappers (signature, camera compression, biometrics, offline store)
  - [x] app/lib/shell/  shared frame (sign-in, lock overlay, language toggle) and the first home pages (advisor, steward, compliance) in screens.dart; split into advisor/ steward/ compliance/ folders when the screens grow
  - [x] one entry file per app: main_advisor.dart, main_owner.dart, main_compliance.dart, main_client.dart (client = placeholder); main.dart is still the device spike
  - [ ] app/lib/client/  Client app screens (needs a client login in the database first)
  - [ ] app/test/  Flutter tests (run by GitHub Actions)
- [ ] .github/workflows/  add: Flutter analyze/test on every push (Linux); web deploy to Cloudflare Pages; iOS/TestFlight build (macOS runner, only on request or tag); Android build
- [x] flutterflow/  REMOVED (empty after the move)

## 2. Flutter app (display only)
Pages, by role. Each page reads one view or RPC. Who uses what: Advisor = iPad app only; Client = iOS, Android and web; Steward = web (MacBook) only; Compliance = web only.
- [ ] Auth: Login, biometric lock screen, device registration notice
- [ ] Advisor: Home (client count, AUM, client table, "New client"), Client Profile, Documents, Tasks
- [ ] Onboarding: step pages (personal, family/beneficiaries, bank + proof, address + proof, documents to sign, signing pages, finish), Drafts, Downloaded (offline). Written so far (app/lib/shell/client_onboarding.dart, fica_upload_views.dart): personal, about, spouse, beneficiaries, ID, proof of address, proof of banking + bank details. Still to do: compliance questions, documents to sign, signing pages, submit, offline drafts.
- [ ] Steward: Advisors overview, Advisor dashboard (acts as that advisor), Commissions, Invoice register, Fraud-flag list, Lead inbox (last)
- [ ] Compliance: Advisors list, Client list/profile (masked), Document viewer (view only)
- [ ] Client portal: My profile, My documents, Withdrawal request
- [ ] Language toggle (EN/AF) in the top-right of every page
- [ ] Theme: #1A536E, #F8F5EB, #FFFFFF, #000000; plain, uncluttered layout
- Device-feature code (in app/lib/core/; device features only):
  - [ ] Live signature widget (fresh each time, finger or Pencil)
  - [ ] Image compression action (<400KB)
  - [ ] Biometric lock + session purge action
  - [ ] Inactivity timer (5 min)
  - [ ] Offline encrypted draft store and sync trigger
  - [ ] validateSouthAfricanID (hint only; server repeats the rule)
- App state kept minimal: session, language, offline queue marker. No business data or logic in app state.

## 3. Supabase
Schemas and objects (names are proposals).
- [ ] Tables (framework): roles, advisors, devices, clients, client_family, client_beneficiaries, client_banking, client_addresses, documents, document_signatures, tasks, withdrawal_requests, invoices, audit_log, fraud_flags, fraud_jobs
- [ ] CSV framework tables: providers, csv_profiles, csv_batches, csv_staging_rows, holdings, commissions
- [ ] Views: advisor_clients, owner_overview, compliance_clients_masked, client_portal_profile
- [ ] RPC functions: save_client (encrypts), get_client (decrypts for permitted role), validate_beneficiaries, validate_sa_id, submit_onboarding, register_device, create_withdrawal_task, record_fraud_flag (the only thing Make.com can call)
- [ ] Triggers: updated_at, audit logging, task SLA timers
- [ ] Edge Functions: assemble_pdf, send_welcome_pack, ingest_csv, backup_hooks
- [ ] Storage buckets (private): fica-images, signatures, signed-documents, csv-quarantine
- [ ] Vault: encryption key and search-hash key
- [ ] pg_cron jobs: reminders, birthday/anniversary notices, SLA alerts
- [ON HOLD] Kanban and Section 14/37/50 tables

## 4. Make.com (peripheral)
- [ ] Scenario 1: fraud check (5.3 in tech.md), confidential, no stored data
- [ ] Scenario 2: outbound notifications (email/SMS/WhatsApp) with minimal content
- [ ] No scenario writes to the database except record_fraud_flag

## 5. Servers
- [ ] SFTP Droplet (DigitalOcean) hardened per approved fixes
- [ ] Backup runner (independent of Supabase), 03:00 SAST nightly, to Proton Drive (tech.md section 7)

## 6. Environments
- [ ] Separate Supabase projects: development (fake data) and production
- [ ] Secrets only in Supabase Vault, GitHub Actions encrypted secrets (build and deploy keys), and the steward's password manager. John never receives production keys.
