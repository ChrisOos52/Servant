# Wealth Advisor: Product Checklist (product.md)

Foundation: Jesus Christ is King and Lord; He alone is glorified through all we do. John serves Him and the steward.
Purpose: serve advisors (make their work easy and stress free) and clients (peace of mind). Not a sales CRM: it manages real, onboarded clients.
Non-negotiables: 1. Security  2. Reliability  3. Simplicity (Land Cruiser / Honda Jazz, not German over-engineering).
Design: clean, uncluttered, nothing decorative. Colours: primary #1A536E and #F8F5EB; secondary #FFFFFF and #000000 (reference: fivetwowealth.com). English + Afrikaans with a top-right toggle.

Status key: [ ] not started | [?] needs steward decision | [ON HOLD] paused: no design or code until steward gives rules

## 0. Steward decisions recorded
- [x] Frontend (15 Nov 2026): FlutterFlow dropped. John builds ONE Flutter codebase through GitHub Actions (visual layer only). Advisors: iPad app only. Clients: iPhone, Android, computer/laptop web. Steward: web (MacBook browser) only. Compliance: web only. Web portals hosted on Cloudflare Pages. See tech.md section 1.
- [x] Advisors own their iPads; biometric lock is the main protection; no company device management
- [x] Signing: a fresh live signature (finger or Pencil) every time; no copied, saved, picked or typed signatures
- [x] Every document sent to a client is protected with the client's ID number
- [x] All sensitive information is encrypted (ID, passport, banking, policy/investment numbers, contact details, addresses)
- [x] Backup time is 03:00 South Africa time
- [x] No real ID numbers until launch (test data only)
- [x] CSV providers not yet engaged: build the intake framework only
- [x] Fraud check uses Make.com + AI vision API under zero-retention terms (see tech.md 5.3)
- [x] PDF render server (22 Nov 2026): DigitalOcean Frankfurt (FRA1, EU) droplet at render.fivetwo.co.za. See tech.md section 1.
- [x] Security standard (22 Nov 2026): OWASP ASVS Level 2 (web, backend, Edge Functions, render server) and OWASP MASVS Level 2 (iPad and mobile apps). See tech.md section 0.

## 1. Users and access (top-level roles: Steward, Advisor, Client)
- Compliance and printer logins are restricted accounts that only the Steward creates. They are not top-level roles (tech.md section 0.3). Steward confirmed (22 Nov 2026).
- Printer portal: the printer uses an iPad (A16 model). Its layout is tablet-first: it fits iPad screen sizes in portrait and landscape, and every control is at least 44 pt (Apple Human Interface Guidelines minimum touch target).
- [ ] Advisor: iPad only, biometric login, sees ONLY own clients, own login tied to email
- [ ] Steward: MacBook/iPad; sees all advisors and AUM, opens any advisor's dashboard with full permissions
- [ ] Compliance officer: any laptop (probably Windows); sees all advisors and clients; view-only; ID number, phone, email blanked; no add/upload/download
- [ ] Client portal: client sees only own profile and documents (no add-forms tabs) + withdrawal requests

## 2. Advisor portal
- [ ] Home: client count, total AUM, client table with key info, "Create new client" link
- [ ] Create new client auto-fills the logged-in advisor's compliance details on 2 pages
- [ ] Client profile: links to ~10 documents (pre-filled, amendable, re-signable); investments block (value, portfolio, product type); target vs actual (CSV) compliance flag
- [ ] Documents tab: all signed documents, opened only on click
- [ ] Birthday and investment-anniversary notifications
- [ ] Tasks tab with scheduling and reminders

## 3. Onboarding (intake + signing)
- [ ] ID or Passport toggle; SA ID check-digit + birth-date match only for ID; none for passport
- [ ] Same validation for spouse, children, every beneficiary (ID, email format)
- [ ] Primary beneficiaries total exactly 100%; secondary total exactly 100%; otherwise save is blocked
- [ ] Bank details typed on the same screen as proof-of-banking photo; address fields on the proof-of-address screen
- [ ] One address component: unit/house, complex/estate, Google Maps suggestion -> one stored string
- [ ] Photos compressed on device to under 400KB; correct orientation (landscape/portrait) on pages
- [ ] Conditional logic decides which documents/pages appear
- [ ] 5 global documents: Advisor Mandate, Statutory Disclosure (Parts 1 and 2), FICA Declaration, Initial Invoice (INV35), Specimen Signature Panel (3 touch signatures)
- [ ] Separate signature per legal clause (Nodes A to E). NEVER one global sign-off
- [ ] Sign on iPad, OR export for remote clients, re-entering the same automation
- [ ] On completion: auto-email welcome pack (welcome letter + signed docs, excluding FICA) to client AND printer person
- [ ] Offline: draft folder, pre-filled questionnaires, "downloaded" clients (max 20), signing offline, auto-upload on reconnect
- [?] Page-by-page document layout discussion with steward (required before document build)

## 4. Background fraud and compliance checks
- [ ] OCR cross-check of ID/bank/address documents against typed data; red flag on Steward dashboard and to advisor
- [?] Bank / Home Affairs live verification: possible via paid verification providers; steward to decide later

## 5. Investments, CSV and money
- [ ] Daily CSV from investment platforms (7 providers for now) via secure drop; parsed into client investments
- [ ] Target (intake rand values) vs actual (CSV) compliance flag
- [ ] Steward: commissions from CSVs, grouped per advisor
- [ ] Invoice register: all onboarding invoices, matched to bank payments, overdue notifications
- [ ] Withdrawal requests: client -> advisor task -> advisor picks product and funds -> manual submit (phase 1) -> CSV watched to auto-complete -> alert after 5 days

## 6. ON HOLD (paused) until steward gives rules
- [ON HOLD] Investment product Kanban pipeline and transfer tracks (broker appointment, new investment, Section 14/37/50)
- [ON HOLD] Onboarding questionnaire fields for transaction type / source company / expected value per product
  Rule: when we reach these, John stops, shows a basic visual prototype, and waits for the steward's step-by-step business rules.

## 7. Last (foundation only)
- [ ] AI lead generation for retirees -> Steward portal -> Steward allocates to an advisor

## 8. Security and continuity (product level)
- [ ] 5 minutes inactivity = automatic logout
- [ ] Biometric mandatory; broken/disabled biometrics = login blocked
- [ ] Nightly 03:00 (SA time) encrypted backup to the steward's Proton Drive business account (database daily, client files incremental), independent of main host, restorable on another provider (tech.md section 7)
- [ ] Free pre-launch security gate before any real client data or real-data pilot (tech.md section 0.4): OWASP ZAP scan, Supabase Security Advisor review, dependency and secret scans, and cross-tenant RLS and session tests. Any high-risk finding blocks the gate.
- [ ] Paid independent penetration test: deferred to a post-launch revenue milestone (onboarding beyond the initial pilot advisors). It does not block launch.

## 9. Steward decisions (Client Onboarding review)
- [x] Clients can be individuals OR entities (trusts, companies). The FIRST question on the form is the investor type; only the fields for that type appear. Entities use a registration number (no SA ID algorithm, no date of birth) and must capture every trustee / director / authorised signatory with their ID number (FICA).
- [x] Date of birth: filled automatically from an SA ID number; typed by hand for passports.
- [x] ONE email to the client: welcome letter + every signed document (including Risk Profilers) in ONE password-protected attachment. Same pack to printer@fivetwo.co.za (mailbox created).
- [x] Disabled Jotform notification emails are not needed.
- [x] Signatures: many signature points (9 fixed + 1 per Risk Profiler). Each drawn fresh.
- [x] Invoice: amount auto-calculated as 1% of investment value + VAT, editable. Steward is NOT VAT registered yet (VAT = 0 until switched on in settings).
- [x] Invoice numbers have NO leading zeros: INV21, INV22, ... and continue at INV21. A number is allocated when a draft client is created; if the draft is cancelled, the number is recycled. Issued invoice numbers are never reused.
- [x] Glacier and Sanlam share code 05310288 (same company).
- [x] Risk Profiler note boxes (Year 1-5, Emergencies) are explanations of what each amount is budgeted for; part of the Record of Advice and legal evidence. Notes are OPTIONAL (steward decision).
- [x] REQUIRED FIELDS RULE (idiot-proofing): every field is required unless the steward marks it optional. Mistakes are shown immediately, in plain words, next to the field, and the advisor cannot move on or submit until fixed. The database enforces the same rules, so nothing incomplete can ever be saved as submitted.
- [x] Web address: wealthadvisor.fivetwo.co.za
- [x] Advisor profile must also hold (from Airtable): qualifications (EN + AF), in practice since, remuneration type (EN + AF), under supervision (EN + AF). Used on the Disclosure page.
- [x] DEADLINE RESOLVED (Option A): Jotform stays live for new clients until the new system is ready. No rushed launch. Onboarding is still the first module to finish.
- [x] Investor types: Individual now. Trust / Company later (not urgent).
- [x] REQUIRED FIELDS: follow the Jotform blueprint exactly (docs/jotform-map.md section 8). Suggested extra conditional rules await steward approval.
- [x] Client pack (one password-protected PDF, emailed to client + printer): Welcome Letter, all signed documents, Risk Profilers of selected products, AND the ID, Proof of Address and Proof of Banking images (now safe because the pack is password protected).
- [x] "Client Personal Information" PDF: internal file copy; also sent to product providers to verify beneficiaries.
- [x] The logged-in advisor's details (name, qualifications EN/AF, in practice since, remuneration type, under supervision) are printed automatically on the Disclosure ("Representative Authorisation & Legal Liability") and the Advisor Mandate ("Advisor:"). NOTE: in today's Jotform PDFs both sections print EMPTY.
- [x] Testing: steward chooses to test with his own real details (his decision; John recommended realistic fake data).

## 10. Advisor onboarding and supervision (new module)
- [ ] Advisor onboarding form: same engine as client onboarding (fields, uploads, fresh signatures, PDFs).
  - The advisor's profile is created as a default HERE, not in Client Onboarding (steward, 19 Nov 2026): name, qualification, in practice since, remuneration type, under supervision (default: yes). The Disclosure prints it, and a client cannot sign the Disclosure while it is empty. Until this form exists, the Steward fills it in with `update_advisor_profile`.
- [ ] Steward "Advisors" tab: view every advisor's details and documents the same way an advisor views a client; Steward can mark details as VERIFIED.
- [ ] Supervision tracker per advisor: product-specific training/tests, regulatory exams (e.g. RE5), qualification; each with a due date and a completed date + proof upload.
- [ ] Reminders to BOTH the Steward and the advisor before each due date and when overdue.
- [ ] When all supervision items are complete: reminder to the Steward to take the advisor off supervision. Changing the status updates future Disclosure PDFs.
- [?] Steward to supply: advisor onboarding documents to sign, uploads required, and the supervision items with their deadlines (from compliance officer / RMCP).

## 11. Steward decisions (round 3)
- [x] FICA uploads (ID, proof of address, proof of banking) accept a PHOTO or a PDF. PDFs are merged into the client pack as pages (no image conversion). [?] For long statements: which pages to include (proposal: advisor ticks the pages, default page 1); size limit for PDFs.
- [x] Disclosure "Representative Authorisation & Legal Liability": all advisor fields (full name, qualifications EN/AF, in practice since, remuneration type EN/AF, under supervision EN/AF) plus NEW mobile number; the printed profile summary includes mobile number and email.
- [x] Mandate "Advisor:" field: advisor's full name only.
- [x] Mandate company list: each ADVISOR has their own code per investment company. Steward portal gets a place to manage each advisor's codes; the mandate prints the codes of the advisor who onboards the client.
- [x] Married COP only: spouse full names + ID required, and the SPOUSE also signs the Client Personal Information document (beneficiary sign-off).
- [x] Every beneficiary (spouse, children, others): ID or Passport choice; SA ID check only for ID; name, ID/passport, relationship, type, % required; mobile/email optional.
- [x] "Did the client agree" = No: explanation required. Spouse beneficiary Primary/Secondary: % required. Mandate: at least one company required.
- [x] ROA products: only selected products create Risk Profilers (the test PDF had all 8 selected).
- [x] Typo corrections approved: docs/legal-text-corrections.md.
- [x] RMCP requirements captured: docs/rmcp-requirements.md.
- [x] Privacy: advisors can never see other advisors' details; clients will only see their own record. Enforced by Row-Level Security and tested.
- [x] Supervision deadlines (from date of appointment): product-specific exams/tests within 1 year; RE exam within 2 years; qualification within 6 years. [?] Compliance officer to confirm whether the qualification is required before coming off supervision.
- [x] Advisor documents received (round 1): Employee Information Form, FAIS Fit and Proper honesty & integrity questionnaire + checklist (annual), FSP 5 (FSCA form, must be completed exactly as issued), example supervision file. Still to come: the advisor contract. Fit and Proper and FSP 5 wording may NOT be changed.

## 12. Steward decisions (round 4)
- [x] Uploaded PDFs: advisor ticks which pages to include; DEFAULT = page 1 only.
- [x] File sizes (steward accepted John's recommendation): photos under 400KB each (guardrail 2.3). Uploaded PDFs: only the ticked pages are kept and their images are re-compressed so each page is under 400KB. Final client pack target under 5 MB, hard limit 8 MB (fits every common mailbox). Documents must still look sharp when printed.
- [x] Test-data findings withdrawn (POA/POB swap, wrong ID): uploads were random test files.
- [x] PIP / DPEP / FPEP screening: add it. YES = flag, client QUARANTINED (onboarding blocked), Steward (manager) approval required.
- [x] Sanctions (FIC TFS list, tfs.fic.gov.za): automate if possible (replaces manual screenshots). A match = flag, client QUARANTINED, Steward approval required. Screening result stored on the client file.
- [x] FICA RISK RATING: built in per client, with scheduled reviews (RMCP: low 5 yrs, medium 3 yrs, high yearly). When a review is due: automatic notifications and the client's compliance status becomes NON-COMPLIANT until an updated, freshly signed risk rating document is completed; then the status returns to COMPLIANT.
- [x] Key detail changes (name, ID, address, bank, authorised person, related party, tax): the change cannot be saved without the required supporting documents (e.g. surname change after marriage = new ID copy + marriage certificate) and re-signed documentation. Any attempt without them = compliance flag to the Steward for manual check.
- [x] Adverse media flag: automatic reminder to the advisor when a qualifying investment is made (RMCP trigger: voluntary lump sum above R10 million not from a retirement fund, listed-company dividend or verified salary). Client compliance status NON-COMPLIANT until the advisor uploads the search screenshots.
- [x] RMCP extra questions ADDED to the Client Onboarding: occupation, business address, purpose of the relationship, source of funds, source of wealth/income, average monthly or annual income. Required (required-fields rule) unless steward marks one optional.
- [x] Advisor module gets the noted staff requirements: TFS screening before appointment and every June; staff PIP/DPEP declaration; FICA training after appointment + annual refresher; annual Fit and Proper; annual POPIA, cyber security and anti-bribery training records; gifts register (under R1 000, declared; more needs Director pre-approval); confidentiality agreement; access revoked on offboarding.
- [x] Policies received: Anti-Bribery, Corruption & Fraud Policy; Electronic Communication & Cyber Security Policy; POPI Policy, Processes & Checklist (all 2026, signed 28/09/2026). Information Officer: Chris Oosthuizen, registration 2026-007043. Retention: minimum 5 years after the relationship/policy ends.
- [x] Steward's real documents are never saved to the repository.

## 13. Steward decisions (round 5, 11 November 2026)
- [x] Push at the end of every session, before a new session starts (guardrail 5.2).
- [x] Employee Information Form: kept inside Wealth Advisor in the advisor's file; automatically e-mailed to tax3@kvdba.co.za, subject "Five Two Wealth - New Advisor", body: "Hi / Please find attached new advisor's PAYE details. Please load the advisor onto your system. / Bless you / Five Two Wealth".
- [x] FAIS Fit and Proper questionnaire and checklist (yearly): reminder one month before it is due.
- [x] FSP 5 (FSCA form): countdown reminder (15 days).
- [x] Supervision deadlines run per advisor from the DOFA (Date of First Appointment): product-specific exams 1 year after DOFA (remind 1 month before); RE exam 2 years (remind 6 months before); qualification 6 years, with a reminder on the 1st, 2nd, 3rd, 4th and 5th anniversary after the advisor JOINED, only while the advisor is under supervision. When supervision ends and the status changes, no supervision reminders are sent.
- [x] Anniversary messages to all advisors: one message per anniversary year (1st, 2nd, ...), written once and locked; it goes to each advisor on that anniversary of JOINING Five Two, never on the DOFA. Advisors who were already in the industry have other DOFAs; the DOFA is only used for supervision.
- [x] RMCP extra questions: ALL required, each with tick boxes (occupation, purpose of the relationship, source of funds, source of wealth, income).
- [x] The "8th" institution/company was a guess and is removed. Seven remain; more can be added later.
- [x] Onboarding data model approved ("Go ahead"): built in migrations 00006 to 00011 (individuals, spouse, beneficiaries, banking, address, FICA uploads with "original sighted", RMCP questions, PIP/TFS quarantine, risk rating and reviews, key-detail change control, adverse media, invoices INV21 with recycling, advisor profile and codes per company, products and Risk Profilers, templates, signatures, supervision tracker).
- [x] Gerrie Cordier's ID number was never saved in the repository (checked). The supervision file stays out of the repository.

## 14. Steward decisions (round 6, 11 November 2026)
- [x] Compliance officer: Year 1 supervision exams are CLASS OF BUSINESS (not product specific). The QUALIFICATION is required before supervision ends. (Corrects section 11 and 13 wording "product-specific".)
- [x] Qualification reminders on the anniversaries of JOINING: confirmed. Employee Information Form goes to the accountant, no password. Disclaimer text for ALL outgoing e-mails supplied (stored in company settings, appended as footer).
- [x] New business from advisors UNDER SUPERVISION must be verified by the Steward: Steward is notified, checks everything, then verifies; the advisor's portal shows "verified". The client is NOT blocked for the advisor meanwhile (details are frozen while the Steward reviews, except when the Steward recommends changes: then the advisor can fix and resubmit). Commission is held back until verified (rule recorded in view client_commission_eligibility; the commission engine comes with the CSV framework).
- [x] Steward workspace: ONE list sorted by priority (1 urgent: new business to verify, PIP/DPEP/FPEP, sanctions holds, FIC reports; 2 high: key-detail change flags, adverse media, risk reviews, overdue items; 3 normal: upcoming deadlines such as RE exam and Fit and Proper, supervision can end). Category filters on the same list. Option chosen by John as the most common and simplest (steward may change).
- [x] VAT switch and e-mail settings live in the Steward portal Settings page (functions update_company_settings / update_company_email_settings).
- [x] New advisor licensing pack: ID copy, matric certificate, ITC (credit bureau) check, Fit and Proper, FSP 5 (+ qualifications if any) are queued automatically to carlhartmann@iafrica.com when the last required document arrives. Subject "Five Two Wealth - New Advisor"; body "Hi Carl / Please find attached documents for a new advisor to be added onto Five Two Wealth's license. / Bless you / Chris Oosthuizen"; replies to chris@fivetwo.co.za. (John corrected "lisense" to "license".)

## 15. Round 8 decisions (12 Nov 2026) - migration 00014
- Birthdays 3 days ahead: advisors on the Steward's workspace; clients on their own advisor's task list. Dismissed = gone for that year.
- Yearly Fit and Proper is ONE round for all advisors: in the chosen month (setting fit_proper_month, January until the steward confirms) Carl is e-mailed to upload the questionnaire; it goes to every advisor's task list (medium priority); weekly reminders until signed; at the 3rd reminder the Steward is told (workspace, medium). Signing closes the task by itself. Carl sees a status table (who has/has not). One e-mail to Carl when everyone has signed; no e-mail per advisor. Individual yearly reminders removed.
- Carl may upload the yearly questionnaire (exception to "compliance is view-only").
- Payroll form never shown to Carl (confirmed). Portal wording for Carl's e-mails approved.
- Carl (carlhartmann@iafrica.com) has a compliance role invite. Logins for the steward and Carl are PARKED until the new Flutter frontend works and is in the test phase.
- The 2026 Fit and Proper round was already done outside the system: the first round run by the system is 2027.
- If Carl has not started the round by the 5th of the chosen month, it shows on the Steward's workspace.
- Priority labels: 1 urgent, 2 medium, 3 normal.

## 16. Round 9 decisions (12 Nov 2026)
- POPIA: no client details or documents by e-mail. The client gets an e-mail with a link to their profile saying their documents are uploaded (guardrail 3.5). Replaces the password-protected client pack e-mail.
- E-mail sending service: Afrihost confirmed it cannot send automated e-mails. Candidates: Resend (recommended), Brevo, Amazon SES. Steward to confirm.
- E-mails to Carl are the one case where replies go to the steward (chris@); all other replies go to info@ (00015).
- Frontend: start when everything else is ready (superseded 15 Nov 2026: FlutterFlow replaced by Flutter built by John; device-feature spike first, see tech.md Phase 1A).

## 17. Round 10 decisions (12-13 Nov 2026) - migrations 00016-00021
- Printer portal: own login (role printer), ONE task page: Print the client pack -> Printed -> Sent with courier. The steward's son runs it (allowed to see the data), the steward oversees it via a "Printer" tab showing the same page.
- Print tasks are NEVER deleted (blocked in the database). Pay R6 per page (setting), counted when the task is SENT; the rate is fixed at that moment. Pay period 28th to 27th; on the 28th the Steward's workspace shows the amount owed.
- Supabase Security Advisor: all app views run as the logged-in person (security_invoker); the "Signed-in users can execute SECURITY DEFINER function" notices are by design (each function checks the role); "Leaked password protection" is a go-live item (may need Pro).
- Incident register with 72-hour deadline (anyone can report; urgent for the Steward until the report reference is recorded).
- Gifts register (anti-bribery): every declaration reviewed by the Steward. Compliance officer can view it.
- Training records: FICA, POPIA, cyber security, anti-bribery, each yearly; first due 30 days after joining (to confirm 30 or 60); on the advisor's task list 30 days ahead, on the Steward's workspace when overdue.
- One-client data export for POPIA requests (Steward only, logged).
- Afrikaans labels for the RMCP questions and tick boxes (steward checks).
- E-mails are sent by the send-emails Edge Function through Resend, max 90 a day (setting); the rest waits until the next day.

## 18. Round 11 decisions (13 Nov 2026) - 00018/00019 changes, 00022, 00023
- Printer: the Steward can Cancel a task (wrong file, error, replaced) with a reason. It leaves the printer's page, stays in the Steward's history, and is never paid. Nothing is ever deleted.
- Training is arranged by the Steward and Carl (virtually). Reminders go to the Steward (one per training type, naming the advisors due); the Steward or Carl ticks off attendance; advisors get no training tasks. Training table for Steward and Carl. [?] in-app watching that marks attendance automatically: steward to decide (needs video hosting).
- Gifts already carry a value in rand (required).
- Data exports: Steward only, from the Steward portal, logged.
- Entity clients built (assumptions in docs/held-comments.md A.00).
- CPD: year 1 June to 31 May; advisors upload certificates with points; total at the top of their CPD page; Steward's advisor table has a CPD column: 0-6 red, 7-12 orange, 13-17 yellow, 18+ green; 1 June: advisors told the new CPD year started, Steward told who ended below 18. Steward or Carl can mark a certificate as checked. [?] automatic reading of certificates (AI, cost per certificate, data processed abroad): steward to approve.
- Resend DNS records (public, not secret) for Afrihost: TXT resend._domainkey = p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQChI+15TRwC10DaNreNyueys2qEh5+Gxb131FQQir5O5Pc05IyidGYK/eIrLhXxoEIZiviZXCYUfZKoFlmm+dyqPy90Y81JvC0Rkjv3rHDdeH+OHfgzQqm2BGxF5ZWsFSwE5BI+pDO/tUuenKRODg5rKsaj4jVzE3EHY/2GYVgWSwIDAQAB ; CNAME rsend = rsend-euw1.forge.rmta.net ; CNAME send = send.forge.rmta.net

## 19. Round 12 decisions (13 Nov 2026) - migrations 00024-00027
- Resend DNS records added at Afrihost by the steward and confirmed live (DNS check via GitHub Actions, workflow dns-check.yml).
- Printer: Cancel only (no delete) - confirmed.
- Training is Carl's job: he schedules a video call in the system (link e-mailed to every advisor), ticks off attendance; the Steward only views the register. Training reminders go to Carl, not the Steward.
- CPD: advisors type the points; Carl checks the certificates (no AI reading). Reminders 1 Jun (steward's text), 1 Sep, 1 Dec, 1 Mar (John's text: points so far), and 15 May final (steward's text), ONLY to advisors below the required points (setting, 18). App notice + e-mail.
- Yearly compliance documents (Fit and Proper and others) replace the old Fit and Proper round: 1 July Carl is reminded; he uploads each document and sends it to groups (Key Individuals = Owners, Advisors, Admin staff = new login role 'staff', or groups he creates); everyone signs IN THE APP; log of who signed; weekly reminders until signed; Steward told at the 3rd; Carl gets one e-mail per document when everyone has signed; not sent by 5 July: on the Steward's workspace. A questionnaire document asks "any YES answers?" with explanation (YES goes to the Steward).
- RMCP labels shortened in English and Afrikaans; "Purpose of relationship" renamed "Purpose of investment / Doel van belegging" (FICA s21A requires the purpose and intended nature of the business relationship).

## 20. Round 13 decisions (13 Nov 2026)
- Training reminders go to the compliance officer AND the Steward (so the Steward sees it is being done); the Steward views the register.
- Quarterly CPD wording approved ("CPD reminder: you have X of the 18 CPD points required by 31 May YYYY. Upload your certificates under CPD.").
- No admin staff group or role for now (revisit if ever needed).
- Carl gets ONE weekly update (Mondays) on the yearly documents, not an e-mail per signature.
- CPD and the Fit and Proper questionnaire are SEPARATE. Carl uploads the Fit and Proper yearly (reminder every 1 July; the first one July 2027; nothing needed for 2026).
- RMCP: "Purpose of investment" has one answer, "Investment advice / Beleggingsadvies", filled in automatically (the law prescribes no list). Labels: Polis wat uitbetaal; Existing investments / Bestaande beleggings; Geskenk; Geskenke.

## 21. Round 14 decisions (17 Nov 2026) - migrations 00039-00040 (details: tech.md sections 10.11 and 12)
- [x] Client birthday reminders for the advisor: already in the daily job (3 days ahead); the advisor app now shows them in a Reminders tab.
- [x] Anniversaries page (advisor): one yearly review per client, anniversary month (default from the one living annuity, otherwise chosen by the advisor, the same field on the Client Profile page), reminder 2 months before, status Pending / In progress / Completed, Completed rolls the next review to next year (audited). The table order is locked: soonest due date first.
- [x] Clients table (advisor): sort by last name (default A-Z), first name, total investment; filter by product held; search by name.
- [x] Advisor-initiated (manual) withdrawal with mandatory proof (image), written reason, full audit trail and a red "Advisor-Initiated (Manual Override)" flag for Compliance and the Steward. The Steward can switch the route off (phase-out). It replaces rule A of tech.md 10.4 for this one route.
- [x] Steward answers of 17 Nov 2026 (migrations 00041 and 00042): first name, middle names and last name are captured separately (as on Jotform); the Risk Profiler amounts are commitments (Planned) and are shown apart from what has really arrived (Invested, from the providers' files); no approval step for a manual withdrawal; PDF accepted as proof.
- [x] Round 14, second answers (17 Nov 2026, migration 00042): the spouse and every beneficiary also have first, middle and last name separately; every FICA file is under 400 KB, a photo and a PDF alike; the column "Invested to date" is simply "Invested". Replaces the per-page PDF rule of section 12.
- [x] Third answers (17 Nov 2026, migration 00043): the people behind an entity (trustees, directors ...) have first, middle and last name separately; the entity's own name stays one field. Upload rules: the advisor is never blocked by a big file (15 MB accepted); FICA files under 400 KB with PDFs stripped to page 1 first; manual-withdrawal proof: photo under 400 KB, PDF up to 2 MB (see john_guardrails.md 2.3).
- Airtable: before the data move the steward splits the names of the few existing clients by hand (or John proposes the split in a separate session). The data move sends first, middle and last name separately.

