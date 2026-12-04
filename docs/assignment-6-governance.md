# LocalEyes — Team, Leadership, IP & Ethics

**Assignment 6 · Technological Entrepreneurship · School of Digital
Technologies, Narxoz University**

Team: Tomiris Suleimenova, Ramazan — two co-founders.
Venture: LocalEyes, a marketplace that helps travellers choose the right
local guide in Almaty, and helps independent guides fill empty dates.
Document date: 1 December 2026.

Everything in this document is either a decision the two of us have taken, or
a fact that can be checked in the product repository. Where a claim is backed
by code, the file is named — section 9 is the index.

> **This file is the source, not the submission.** Assignment 6 and the final
> defense are defended together, so sections 2–8 below are merged into
> `final-defense-brief.md` (sections 10–16), and that single brief is what goes
> to Canvas. Edit here, then re-merge — or edit the brief and keep this in step.

---

## 1. Why this document exists

An MVP that works is not a company. Three things sink two-founder ventures
long before the market does: a disagreement nobody has a rule for, equity
that was never earned, and intellectual property that turns out to belong to
somebody else. This document fixes all three in writing, before the final
defense and before the first outside money or the first hire.

---

## 2. Founding team: roles and decision governance

### 2.1 Roles and areas of authority

Two founders cannot run a committee. We use the rule that every serious
product company ends up with: **one directly responsible individual (DRI) per
domain, with the final say inside it.** The other founder may argue, but does
not get a veto.

| Domain | DRI | Final say on |
| --- | --- | --- |
| Company, fundraising, legal and IP; architecture, infrastructure, security, data | **Tomiris — CEO / CTO** | What we sign, how it is built, what the stack is, what ships to production, how data is stored and protected |
| Product, UX, marketing, customers and pricing | **Ramazan — CPO / CMO** | What we build next, what it looks like, what we charge, how we talk to guides and travellers |
| Anything crossing both (hiring, equity, a pivot, a contract above 500 000 ₸, anything irreversible) | **Both, jointly** | Requires two yeses — see 2.2 |

Both founders are full-time on the venture after graduation; until then both
are at 20+ hours a week, which is the basis of the vesting schedule in
section 3.

### 2.2 How a deadlock is broken

We borrow Amazon's distinction between reversible and irreversible decisions,
because it decides *how much process* a disagreement deserves.

1. **Reversible (a "two-way door")** — ship it, measure, revert if it was
   wrong. The DRI decides alone, same day. Most product and engineering
   decisions are here.
2. **Irreversible (a "one-way door")** — pricing model, a pivot, equity, a
   signed contract, anything touching user data. These need both founders.
3. **If the two of us disagree on a one-way door:** the founder proposing the
   change writes a one-page memo — problem, options considered, the decision
   asked for, how we will know in 30 days whether it was right. The other
   responds in writing within 48 hours. Arguing in writing kills most
   deadlocks, because most of them are a misunderstanding.
4. **Still deadlocked after a week:** our named academic advisor acts as
   tie-breaker. The tie-break is advisory but binding by agreement between
   us, and the decision is recorded in the decision log.
5. **Terminal deadlock** (we cannot work together at all): the buy-sell
   clause in section 3.4 applies. Nobody is trapped and the company is not
   frozen.

We keep a **decision log** — a single document with date, decision, owner,
and the 30-day review date. It costs five minutes per decision and it is what
makes "we agreed in September" verifiable.

---

## 3. Equity split and vesting

### 3.1 The split

**50 / 50 between the two founders**, with full vesting conditions.

The justification is contribution and risk, not seniority:

| Factor | Tomiris | Ramazan |
| --- | --- | --- |
| Idea and customer discovery (8 guide interviews, traveller research) | Lead | Support |
| Product, UX and go-to-market | Support | Lead |
| Implementation of the MVP (client, API, database) | Shared | Shared |
| Infrastructure, security, data model | Lead | Support |
| Time committed | Full-time from graduation | Full-time from graduation |
| Capital at risk | Equal | Equal |
| Opportunity cost | Equal | Equal |

Both of us carry the same risk and the same hours. An unequal split would
have to be justified by one of those being unequal, and it is not. We
deliberately reject the "idea premium" argument: the idea was worth nothing
until it was built and shown to guides.

### 3.2 Why 50/50 is safe here

A 50/50 cap table is usually criticised for one reason: corporate deadlock.
We remove that objection rather than skewing the split to 51/49 for the sake
of it:

- domain authority (2.1) means the day-to-day never needs a vote;
- the escalation ladder (2.2) ends in a named tie-breaker;
- the buy-sell clause (3.4) ends a relationship that cannot be repaired.

### 3.3 Vesting

Standard four-year vesting, applied to **both** founders equally:

- **4-year vesting, 1-year cliff.** Nothing vests in the first twelve months;
  at twelve months 25 % vests at once, then monthly for 36 months.
- **Credit for time served:** the clock starts at the date of first
  substantial contribution (October 2026, the start of the capstone build),
  not at the date of incorporation. Work already done is not punished by a
  late legal formality.
- **No single-trigger acceleration.** An acquirer wants founders who stay.
- **Double-trigger acceleration:** 100 % of unvested shares accelerate if the
  company is acquired *and* the founder is terminated without cause or
  materially demoted within 12 months of the acquisition.
- **Unvested shares are repurchased at nominal value** when a founder leaves;
  they return to the option pool, which is exactly what prevents dead equity.

### 3.4 Leaver provisions and the buy-sell clause

| Case | Definition | Unvested | Vested |
| --- | --- | --- | --- |
| **Good leaver** | Resignation after honest effort, illness, family reasons | Forfeited, repurchased at nominal | Kept |
| **Bad leaver** | Cause: breach of the PIIA, competing venture, dishonesty, conviction | Forfeited | Company may buy back at the lower of cost and fair value, within 90 days |
| **Terminal deadlock** | 2.2 step 5 | — | Shotgun clause: either founder may name a price per share; the other must either sell at that price or buy at that price within 30 days. The person naming the price cannot name an unfair one, because they may end up on either side of it. |

---

## 4. Hiring discipline — "hire slow"

The MVP is built by the two of us. The next three people are the first ones
we will pay, so each is defined by a **scorecard** before the first interview:
a mission, measurable outcomes, the competencies that predict them, and what
the first 90 days must produce. We hire against the scorecard, not against a
CV and a good conversation.

### 4.1 Hire #1 — Backend / Platform Engineer (first hire, month 1–2)

**Mission.** Make LocalEyes able to take money and stay up: payments,
reliability and the production environment, so the founders can stay on
product and supply.

**Outcomes (12 months).**
1. Payments live end to end — deposit at booking, payout to the guide after
   the tour, refunds — with reconciliation that matches the bank to the day.
2. Production on a managed platform with TLS, backups tested by restore,
   error monitoring and p95 API latency under 400 ms.
3. Routing and basemap migrated off the demo services named in the licence
   audit (section 6.3).

**Competencies.** Node.js and MongoDB in production; payment integration
(Kaspi / Stripe-equivalent) end to end at least once; writes tests without
being asked; explains trade-offs in plain language; comfortable being the
only engineer besides a founder.

**First 90 days.**
- Day 30: production environment with CI, monitoring and restore-tested
  backups; the OSRM demo dependency removed.
- Day 60: payment integration in sandbox, full happy path plus refunds.
- Day 90: first real payment taken from a traveller; zero P1 incidents open
  for more than 24 hours.

### 4.2 Hire #2 — Supply Growth Lead / Guide Community Manager (month 3–4)

**Mission.** Fill the marketplace side that cannot be bought with ads: real,
verified local guides who keep their calendars current.

**Outcomes (12 months).**
1. 60 verified guides live, of whom 40 publish at least two tours.
2. Guide activation (sign-up → first published tour) above 60 % within 7 days.
3. Monthly churn of active guides below 10 %.

**Competencies.** Has recruited a supply side before (couriers, tutors,
hosts — the domain matters less than the motion); speaks Kazakh and Russian;
comfortable on the phone and in person with people who do not read email;
numerate enough to run a cohort analysis without help.

**First 90 days.**
- Day 30: 20 guides onboarded by hand, with the objections written down.
- Day 60: an onboarding flow that works without the founders in the room.
- Day 90: 40 verified guides, 25 of them with live tours, activation above
  50 %.

### 4.3 Hire #3 — Trust & Safety / Operations Specialist (month 6, when volume justifies it)

**Mission.** Make "verified" mean something, and keep the first meeting
between two strangers safe.

**Outcomes (12 months).** Identity verification running on every guide and
local; dispute resolution under 48 hours; zero unresolved safety incidents;
review integrity (no fake reviews reaching the feed).

**Competencies.** Operations or compliance background; judgement under
ambiguity; documentation habit; data-protection literacy under the
Kazakhstan law.

**First 90 days.** Day 30: verification policy and vendor chosen. Day 60:
verification live, backlog cleared. Day 90: incident and dispute playbooks
written, with first-response time under 4 hours.

### 4.4 Hiring process (same for all three)

Scorecard → structured screen against the outcomes → a **paid** two-day trial
on a real problem → two reference calls with former managers → offer. No hire
is made on a "good feeling"; no hire is made by one founder alone.

---

## 5. Firing and offboarding discipline — "fire fast"

Firing fast is not firing suddenly. It means the problem is named early,
measured against something objective, and resolved in weeks rather than
quarters.

### 5.1 Objective triggers

A corrective review starts automatically when any of these is true:

- two consecutive months of missed scorecard outcomes, with no external cause
  recorded;
- a 90-day plan missed by more than 30 % on its measurable targets;
- a trust-and-safety or data-protection breach (one is enough);
- repeated unilateral decisions outside the person's area of authority after
  one written warning;
- for a founder: sustained commitment below the agreed hours for a month
  without an agreed reason.

### 5.2 The 30-day corrective review

1. **Day 0** — a written document: what was expected, what happened, the gap,
   the two or three measurable things that must be true in 30 days, and the
   support being offered (time, tools, scope reduction).
2. **Weekly checkpoints** — 30 minutes, written notes, no surprises.
3. **Day 30** — one of two outcomes, in writing: the plan is met and closed,
   or employment ends. There is no third extension; the extension is the
   thing that kills small teams.

A founder gets the same process, run by the other founder, with the advisor
present at day 0 and day 30.

### 5.3 Equity clawback and buy-back

- Unvested equity is forfeited on the last day of employment and repurchased
  at nominal value.
- Vested equity follows the good-leaver / bad-leaver table in section 3.4.
- Options granted to employees follow the same vesting shape, with a 90-day
  post-termination exercise window.
- Any payment stops on the last day; no severance beyond what the labour law
  of Kazakhstan requires, and no silent "consultant" arrangements.

### 5.4 Offboarding checklist (same day)

Access revoked (GitHub, MongoDB Atlas, hosting, domain, Canva, bank);
devices returned; the PIIA re-confirmed in writing, including the assignment
of anything created and the confidentiality obligation; a written handover of
anything only that person knew; the cap table updated and the change
recorded in the decision log.

---

## 6. Intellectual property

### 6.1 Assignment and chain of title

Everything created for LocalEyes — source code, UI and design system, copy,
datasets, the brand — is assigned to the venture entity:

- **Founders** sign a Proprietary Information and Inventions Agreement
  (PIIA) assigning all work created for LocalEyes from the first commit
  (October 2026) onward, with confidentiality and a non-solicit.
- **Contractors and interns** do not start work before a work-for-hire
  contract with an explicit assignment clause. Under Kazakhstan law a
  contractor keeps copyright by default — that default is exactly the gap due
  diligence looks for.
- **Traceability**: commits are made from accounts tied to named founders, so
  authorship of every file is on the record.

Status: documented and drafted (`docs/ip-and-licences.md`); signatures
pending the registration of the legal entity.

### 6.2 What is actually defensible

| Asset | Protection | Timeline |
| --- | --- | --- |
| Source code, UI, design system | Copyright on creation; proprietary `LICENSE` in the repository | Done |
| Brand "LocalEyes" | Trademark, classes 39 and 42, National Institute of Intellectual Property of Kazakhstan | File before the first paying customer |
| Verified guide and local dataset, the honest-facts schema (difficulty, walking time, real group size, language level), reviews tied to confirmed bookings | Trade secret: held behind the API, never exported, access-controlled | Continuous; written up before any investor round |
| Matching logic | Trade secret, deliberately **not** patented | — |

We do not file a patent. A small matching heuristic is cheap to work around
and expensive to defend; the moat is the dataset of guides and of reviews
that are attached to bookings a guide actually confirmed — which a competitor
cannot copy without repeating the work.

### 6.3 Third-party, open-source and AI audit

Full audit: `docs/third-party-licences.md`. Summary:

- **No copyleft in the shipped product.** Every dependency is MIT, BSD-3,
  BSD-2 or Apache-2.0 — `provider`, `flutter_map`, `http`,
  `shared_preferences`, `flutter_secure_storage`, `image_picker`, `express`,
  `mongoose`, `bcryptjs`, `jsonwebtoken`, `cors`, `dotenv`. Nothing GPL or
  AGPL is linked, so the client and server stay closed-source.
- **MongoDB** is SSPL; using a managed Atlas cluster removes the question
  entirely, since we do not offer MongoDB itself as a service.
- **Fonts and photographs.** Plus Jakarta Sans under the SIL OFL (licence
  shipped in `assets/fonts/`); the seven tour photographs from Wikimedia
  Commons under CC0 / CC BY-SA with per-photo attribution carried in the
  product. CC BY-SA is share-alike, so these are placeholders to be replaced
  with photographs the guides own.
- **One photograph is not cleared, and we are saying so.** The picture on the
  sign-up screen came from a travel blog that licenses nothing, so it is
  being replaced before the web build is shared. We keep it in this audit
  rather than quietly swapping it, because the point of an audit is that it
  catches our own mistakes too.
- **The brand mark and the app icon are generated images.** We made them with
  ChatGPT and Gemini, and the providers assign the output to whoever prompted
  it, so no third party has a claim. The limitation is the other direction: a
  work with no human author is generally outside copyright, so copyright will
  not stop a competitor from copying the mark. That is an argument *for* the
  trademark filing above, not against the mark — registration does not ask
  who drew it.
- **Two blockers for commercial use, found by this audit:** the OSRM demo
  routing server (`router.project-osrm.org`) is explicitly not for
  production, and Esri basemap tiles need a paid plan. Both are on hire #1's
  90-day plan.
- **AI-generated content.** Parts of the code and copy were produced with an
  AI coding assistant and reviewed and committed by the founders. The
  repository contains no model weights and no third-party training data;
  output of the tool belongs to the party that commissioned it under the
  provider's terms.

---

## 7. Ethics and UX audit

### 7.1 What we found in our own product, and fixed

An honest audit of our own screens found two deceptive patterns that we had
built without thinking:

1. **An unearned trust badge.** Every profile showed "ID verified" although
   nothing in the app verified an identity document. In a marketplace where
   the product promise is *trust*, that is the worst possible lie. It now
   reads "ID not verified" until a real check exists, and the verification
   flag lives on the account (`isVerified`, default false).
2. **Invented social proof.** The profile displayed "6 trips" and "4.9 as a
   guest" as hard-coded numbers. They are now counted from real records —
   bookings, meetups, bookmarks — and show a dash when the server has not
   answered.

### 7.2 Standing safeguards

| Risk | Safeguard |
| --- | --- |
| Fake or bought reviews | A review requires a booking of that tour, confirmed by the guide and not yet reviewed, and spends it. The rating is recomputed from reviews; it cannot be written by hand |
| Algorithmic bias | Matching is a transparent overlap of interests the user picked themselves — no model, no inferred attributes, no proxy for ethnicity, gender or income. The reason for a match is shown in words ("you both like coffee and photography") |
| AI hallucination | No generative AI in the product surface. The app shows what guides wrote and what the database holds |
| Dark patterns in billing | A paid tier buys a fixed period and stops on its own: nothing renews automatically, no card is stored, and the end date is on the profile and the plans screen. Money moves by transfer, so a guide stops paying by not paying again. Price and period are on the same screen as the button |
| Safety of a first meeting | Meetups default to a public meeting place, chosen from a list; the local confirms or declines; both sides see the status |
| Pressure selling | No countdown timers, no "3 people are looking at this", no fake scarcity |

---

## 8. Data privacy and security

### 8.1 What we collect and why

| Data | Why | Where |
| --- | --- | --- |
| Name, email, bcrypt password hash | To have an account at all | MongoDB |
| Interests, saved tours and locals | To match and to show your own lists | MongoDB, on the account |
| Booking requests, meetup messages, chat | To let two people arrange a tour | MongoDB |
| Published tours and local profiles | Public inside the app by design | MongoDB |
| Usage events (`tour_viewed`, `booking_requested`, …) with an account id | To see which parts of the app are used | MongoDB; no message text, no email |
| Theme, display name, trip notes | Convenience, never leaves the phone | Device storage |
| Session token | To stay signed in | iOS Keychain / Android Keystore |

### 8.2 Compliance with the Kazakhstan law and GDPR principles

- **Informed consent, recorded.** The sign-up checkbox links to the policy
  that ships inside the app, and the server stores `acceptedTermsAt` with the
  account.
- **Published privacy policy** — `assets/legal/privacy-policy.md`, rendered
  in the app by `PolicyScreen` and readable before signing up. One file, so
  the document in the repository and the one in the app cannot drift apart.
- **Purpose limitation and minimisation.** No data is collected that a
  screen does not use; analytics carry an account id and short labels only.
- **Right of access and correction** — the profile shows everything held and
  everything published is editable.
- **Right to erasure** — *Profile → Privacy and data → Delete my account*
  calls `DELETE /api/me`, which deletes the account, its bookmarks, bookings,
  messages, published tours, local profile and usage events in one request.
  Nothing is retained "just in case".
- **No sale of data, no third-party analytics SDK, no advertising.** The map
  and routing services receive coordinates only; the demo store API receives
  nothing about the user.

### 8.3 Security of what we store

Passwords as bcrypt hashes; JWT session tokens in the device's secure
storage, not in a preferences file; every endpoint that touches account data
checks ownership on the server (a traveller cannot confirm their own booking,
a guide cannot edit another guide's tour, only the local answers their own
meetup requests); uploads limited by type and size.

### 8.4 Known gaps, owned and scheduled

### Closed since the last version of this document

Three of the four gaps named here were ours to fix, so we fixed them while
putting the web build online rather than leaving them on a future hire:

| Was | Now |
| --- | --- |
| API over plain HTTP on a laptop | Deployed behind TLS on a managed host; the browser build cannot reach it any other way |
| JWT secret in a local `.env`, falling back to a secret that is in this repository | The hosting platform generates and holds it, and the server **refuses to start** in production without it (`server/src/index.js`) |
| No rate limiting on auth | 20 attempts per IP per 15 minutes on `/api/auth` (`server/src/rate_limit.js`) |
| CORS open to every origin | An allowlist, `ALLOWED_ORIGINS`; open only in local development |

### Still open

| Gap | Risk | Fix | Owner |
| --- | --- | --- | --- |
| No identity verification | "Verified" means nothing yet | Verification vendor | Hire #3, day 60 |
| Uploaded photographs sit on an ephemeral disk | A restart loses what guides uploaded | Object storage (S3-compatible) | Hire #1, day 30 |
| The rate limiter counts in one process | Several instances would each count separately | Shared store once the API scales past one instance | Hire #1, when it scales |

Stating these is deliberate: a panel or an investor will find them anyway,
and a team that names its own gaps with an owner and a date is more credible
than one that claims there are none.

---

## 9. Evidence index

| Claim | Where to check |
| --- | --- |
| Proprietary licence and IP ownership | `LICENSE`, `docs/ip-and-licences.md` |
| Third-party and AI licence audit | `docs/third-party-licences.md` |
| Privacy policy shown in the app | `assets/legal/privacy-policy.md`, `lib/screens/policy_screen.dart` |
| Consent recorded with a timestamp | `server/src/routes/auth.js` (`acceptedTermsAt`) |
| Account deletion removes everything | `server/src/routes/me.js` (`DELETE /`) |
| Token in Keychain / Keystore | `lib/data/local_store.dart` |
| Reviews require a confirmed booking | `server/src/routes/tours.js` (`POST /:id/reviews`) |
| Ownership checks on tours and bookings | `server/src/routes/tours.js`, `server/src/routes/bookings.js` |
| Honest verification state and counted stats | `lib/screens/profile_screen.dart` |
| Usage funnel for empirical proof | `server/src/routes/events.js`, `GET /api/events/summary` |
| Automated checks | 148 tests, `flutter analyze` clean |
| The product running, for anyone to open | <https://tomiris24.github.io/localeyes/> — published from `.github/workflows/deploy-web.yml` |
| CORS allowlist, required production secret, auth rate limit | `server/src/app.js`, `server/src/index.js`, `server/src/rate_limit.js` |

---

## 10. What we are asking the panel to accept

The product works end to end: accounts with roles, tours a guide publishes
and manages, bookings a guide confirms, reviews that only a confirmed booking
can buy, chat, meetups with locals, offline notes. The governance around it
is written down before it is needed: who decides what, what each founder has
to do to keep their shares, who we hire next and how we let them go, who owns
the code, and what we do with the data of the people who trust us with it.
