# LocalEyes — Defense Brief

**Technological Entrepreneurship · School of Digital Technologies,
Narxoz University**

One report for both deliverables: the final defense (sections 1–9) and
Assignment 6 — team, leadership, IP and ethics (sections 10–16).

Project: **LocalEyes** — a marketplace that helps travellers choose the right
independent local guide in Almaty, and helps those guides fill the dates they
currently lose.
Team: Tomiris Suleimenova, Ramazan.
Academic instructor: Ernazaruly Bakdaulet · Submission date: 8 December 2026

Every number below is either measured in our own research, computed from our
own product, or an assumption stated as an assumption. Section 9 lists every
assumption with the way to check it, because a panel is entitled to ask
"where does that come from?" about any figure on any slide.

---

## 1. Problem and value proposition

### The pain, as the people we interviewed describe it

Base: **57 screened interviews — 37 travellers and 20 guides** — logged in the
team's evidence workbook with one row per interview, plus 20 recorded sessions
on the MVP itself.

- **Travellers cannot choose.** Profiles across Instagram, Google Maps and
  TikTok look identical and never say the things that decide the day: how hard
  the walk is, how long you are actually on your feet, how many people will be
  in the group, and how good the guide's English really is. Median search time
  **2 hours** (3 hours among those who searched at all, 36 travellers);
  **28 %** spend five hours or more, the worst case 48. Finding a trustworthy
  guide was confirmed as hard by **62 %** of those asked.
- **Guides have no steady flow.** **12 of 20** guides report idle days — a
  median of **4 sellable days a month**, about **$280 of forgone income** at
  their own prices — and spend a median of 4 hours a week, up to **24**,
  chasing clients on Instagram and TikTok.
- **The pain is in the independent half of the supply.** Nine of the twenty
  guides sell through an agency and score their pain at **2 of 5**; the ones
  who sell for themselves score **4**. That gap is the beachhead, and the
  answer to "don't agencies already solve this?"
- **One hypothesis died, and it is reported.** We expected travellers to be
  unable to judge a fair price: only **16 %** were, so H4 is invalidated. The
  price stays fixed on the tour because it ends haggling for the guide, not
  because travellers were lost without it.

### As-Is vs To-Be

| Step | As-Is (today) | To-Be (LocalEyes) |
| --- | --- | --- |
| Discover a guide | Instagram hashtags, 2GIS, hostel advice, screenshots in WhatsApp | One feed of guides with the same four honest facts on every tour |
| Compare | Impossible: nobody states difficulty, pace, group size or language level | Compare on the facts that decide the day; filters and a 3-question match |
| Trust | Reviews of unknown origin, no identity, no history | Reviews only from bookings the guide confirmed; rating computed, not typed |
| Agree a date | Direct messages, back and forth over days | The guide's own dates are published; one request, one answer |
| Agree a price | Negotiated in chat, different for every traveller | Set on the tour; total computed by the server |
| After the tour | Nothing, the relationship ends | The review is attached to the booking and strengthens the next search |

**Traveller time to choose: 120 min → 10 min ≈ 12× better.**
The 10 minutes is what the usability sessions show: the facts needed to pick
are on the card and the tour screen, so comparison stops being archaeology.

**Guide time per booking: ~3 h of chasing → ~15 min ≈ 12× better,** and the
4 lost days a month become sellable because the calendar is visible to people
already looking.

> The 10× claim is deliberately stated as a time ratio, not a revenue
> multiple: time is what we measured in interviews, revenue is what follows
> from it.

---

## 2. Beachhead market and persona

**Beachhead:** independent, non-agency guides in Almaty running small-group
day tours (Kolsai, Charyn, Big Almaty Lake, Shymbulak, city walks), and the
independent travellers aged 23–35 who book them.

Why this beachhead: both sides are reachable without permission from anyone
(no agency gatekeeper), the purchase is small and fast, the pain is acute on
both sides, and the whole loop — discover, book, run the tour, review — fits
in one city we can reach on foot.

**End-user persona — traveller.** 23–35, independent, arrives with 2–5 free
days, searches Instagram, 2GIS and Google Maps, reads reviews, distrusts
them, and still cannot tell which guide fits their pace and language. Books
within 48 hours of arriving.

**End-user persona — guide.** 23–40, 1–7 years guiding, speaks RU/KZ and
some EN, runs 8–14 paid days a month, sells through a personal Instagram
account, loses the gaps between bookings.

---

## 3. Market sizing, bottom-up

All figures are built from the unit we actually sell, not from a top-down
tourism statistic.

**The unit:** one booked tour. Average price per person **$50**, average
group **4 travellers** → **$200 gross transaction value (GTV)** per booking.

| Level | Definition | Calculation | Value |
| --- | --- | --- | --- |
| **TAM** | All guided day tours sold by independent guides in Kazakhstan | 2 000 independent guides × 10 paid days/month × $200 × 12 months | **$48.0 M GTV / year** |
| **SAM** | Almaty independent guides, bookings that can be made online | 400 guides × 10 paid days/month × $200 × 12 months | **$9.6 M GTV / year** |
| **SOM (3 years)** | A realistic share of Almaty: 120 active guides, 8 bookings each per month | 120 × 8 × $200 × 12 | **$2.3 M GTV / year** |

At our 12 % blended take rate, the SOM is **≈ $276 K of net revenue a year**
by year three — the number that matters to us, as opposed to the GTV number
that flatters a slide.

Guide counts are estimates to be validated by a census of Instagram and 2GIS
listings (see section 9); the per-booking economics are measured from the
tours in our own database and the prices our interviewees quoted.

---

## 4. Decision-making unit and buying process

A consumer marketplace still has a DMU — it is simply spread across two
sides and, for group trips, across the group.

| DMU role | Who it is here | What they need from us |
| --- | --- | --- |
| **Champion** | The guide who publishes, and the friend in a travelling group who organises | A profile that makes them look credible; a link they can send |
| **End user** | Everyone on the tour; the guide running it | Honest facts before booking; a calendar that stays current |
| **Economic buyer** | The traveller paying for the group — or, for corporate and university groups, the office manager / HR | A clear total, a receipt, no renegotiation on the day |
| **Blocker** | Tax and licensing status of the guide (self-employment registration), and finance departments for corporate groups that need an invoice from a legal entity | Guides onboarded with their status recorded; invoicing for corporate bookings |
| **Influencers** | Hostel and hotel staff, travel bloggers, 2GIS and Instagram reviews, other guides | Referral links, visible review integrity |

**Four-stage buying process**

1. **Awareness** — Instagram, a hostel recommendation, a friend's link.
   *Our lever:* guides share their LocalEyes page instead of a DM thread.
2. **Consideration** — comparing three or four guides on pace, group size and
   language. *Our lever:* the four honest facts, visible on every card.
3. **Purchase** — request a date, the guide confirms, deposit taken.
   *Our lever:* the price is on the tour; the server computes the total.
4. **Post-purchase** — the review, and the next trip. *Our lever:* a review
   is only possible from a confirmed booking, so the next traveller's search
   is better than this one's.

---

## 5. MVP, usability proof and iteration

### Architecture, one line per layer

Flutter client (iOS, Android, web) → REST API on Node + Express → MongoDB.
JWT sessions, bcrypt password hashes, ownership checked on every route that
touches account data. Photographs uploaded by guides are served from our own
host. Analytics are our own events endpoint; no third-party SDK.

The web build is what makes the demo openable: the same codebase compiled for
a browser, published on GitHub Pages, talking to the API on Render and a
MongoDB Atlas cluster. The API only answers browsers from our own origin, and
refuses to start without a session secret from the hosting platform.

### What works end to end today

Accounts with roles (traveller / guide) · a three-card intro on first launch ·
password reset by a one-time code sent to the address · tours published, edited
and taken down by their owner · bookings requested, confirmed, declined and
cancelled · reviews that only a confirmed booking can buy · chat between the two
sides · feedback about the app itself, read in the admin page beside the account
that wrote it · meetups with locals with a public meeting place · map with
routing, drawn in the app's own light or dark theme · offline trip notes ·
account deletion that really deletes.

### Usability testing

20 recordings, 23–26 November 2026, 13–16 participants (3 guides).
Ten sessions were interview and app feedback in one sitting; five were
interviews only; five were feedback on the MVP only. Register with links:
`docs/user-research.md`.

### Product Iteration Matrix

| # | What we observed | Insight | Change shipped | Result |
| --- | --- | --- | --- | --- |
| 1 | "Every profile says the same thing" | Comparison is impossible without stated facts | Difficulty, time on your feet, real group size, language level and meeting point became required fields on a tour | Travellers in later sessions chose without asking us questions |
| 2 | "Reviews everywhere are fake" | A rating is only worth what stands behind it | A review requires a booking the guide confirmed, and spends it; rating recomputed from reviews | Ratings cannot be bought or typed in |
| 3 | Guides: "I lose days nobody can see" | Supply needs to publish, not negotiate | Guides publish, edit and withdraw their own tours with their own dates | The lost-days problem has a product answer |
| 4 | Profile showed "ID verified" and invented trip counts | A badge nobody earned is a dark pattern in a trust marketplace | Badge now reads "ID not verified"; the three numbers are counted from real records | The product no longer claims what it cannot prove |
| 5 | "I'd meet a local, but not somewhere empty" | Safety is part of the product, not a disclaimer | Meetups default to a public meeting place; the local confirms or declines | Safety is a default, not a warning |
| 6 | A tester opened the web link cold: no onboarding, the extra sections hidden behind "+", a light map inside a dark app | Discovery is not a feature list, it is the first thirty seconds | Three intro cards on first launch, a "More in LocalEyes" block on the feed, and the map basemap follows the app's theme | The four defects that one unprompted message named are closed, and the message is entry 37 of the feedback log |
| 7 | Google and Apple sign-in, a share button and two settings rows answered a tap with "not connected yet" or with nothing | A button that does nothing is the same lie as a badge nobody earned, in a smaller font | They are gone: the social block, the share action on a tour cover, Payment methods and App language. Rows that only state a fact no longer wear a chevron | Everything on screen that looks tappable now does something |
| 8 | Feedback arrived by Telegram, outside the product, and nobody else could see it | A marketplace that asks for trust should be able to hear a complaint in its own app | *Messages → LocalEyes team*: optional stars and a text box, stored apart from tour reviews and shown in the admin page with the account that wrote it | Feedback is evidence with a name and a date, not a screenshot in a chat |

_To be completed before the defense: per-task success rates and the two
places where testers lost the most time (section 9)._

---

## 6. Business model and pricing

**Archetype: marketplace take rate**, with an optional subscription for
guides who want volume. Not SaaS-only: the guide's willingness to pay follows
bookings, not seats.

**Value metric: a confirmed booking.** We charge when the guide earns, never
for listing, never per seat of software.

| Tier | Price | Take rate | For whom |
| --- | --- | --- | --- |
| **Listed** | Free | 15 % of each booking | A guide testing the platform; no fixed cost, no risk |
| **Pro** | $19 / month | 10 % | A guide running 6+ tours a month: priority in the feed, identity verification, calendar analytics |
| **Studio** | $49 / month | 7 % | A small team of guides: several profiles, featured placement, exports and invoicing for corporate groups |

Travellers pay nothing beyond the tour price. Cost-plus pricing is rejected
explicitly: our marginal cost per booking is a few cents of compute, so
cost-plus would price the product at zero while the value delivered is a day
that would otherwise not have been sold.

**Why these three:** the free tier removes the reason to say no; Pro pays for
itself at six bookings a month ($19 fixed against 5 points of saved
commission on $1 200 GTV = $60 saved); Studio is for the guides who already
employ others and need invoices.

---

## 7. Unit economics

Measured where possible, assumed where not; both are labelled.

| Metric | Value | How it is derived |
| --- | --- | --- |
| GTV per booking | **$200** | $50 per person × 4 travellers — our own tour prices and interview quotes |
| Bookings per active guide per month | **6** | Conservative: interviewees run 8–14 paid days, we claim the gaps |
| GTV per active guide per month | **$1 200** | 6 × $200 |
| Blended take rate | **12 %** | Mix of free (15 %) and Pro (10 %) tiers |
| **ARPU** (per active guide, monthly) | **$144** | $1 200 × 12 % |
| Payment processing and hosting | 3 % of GTV + $4 | Acquirer fee plus infrastructure per active guide |
| **Gross margin** | **≈ 75 %** | ($144 − $36) ÷ $144 |
| **Monthly churn** (active guides) | **12 %** | Assumption for year one; seasonal city, supply churn is high |
| **Blended CAC** | **$150** | Field acquisition of a guide plus the demand-side spend needed to fill their first dates |
| **LTV** | **$900** | ARPU × gross margin ÷ churn = 144 × 0.75 ÷ 0.12 |
| **LTV / CAC** | **6.0×** | Target ≥ 3× ✓ |
| **CAC payback** | **1.4 months** | CAC ÷ (ARPU × GM) = 150 ÷ 108 ✓ (target ≤ 12) |

**Sensitivity — the panel's favourite question.** If churn is twice as bad
(24 %) and CAC twice as high ($300), LTV falls to $450 and LTV/CAC to 1.5× —
below the bar. That is the number to watch: **retention of guides, not
acquisition of travellers, is what makes or breaks this business**, which is
why the first growth hire is a supply-side role with a churn target in their
90-day plan.

**Break-even:** fixed costs in year one are two founders' stipends plus
hosting ≈ $1 500 / month. At $108 of gross profit per active guide per month,
the business covers itself at **≈ 14 active guides** — a number the beachhead
can reach.

---

## 8. Traction and evidence

**From the product's own database, 4 December 2026:**

| Number | Value | What it means |
| --- | --- | --- |
| Accounts | **32** | Registered outside the founding team; 12 of them guides |
| Came back | **5** | Signed in on a later day than they registered |
| Paying guides | **3** | On a paid tier, each matched against a transfer and carrying its receipt |
| Claims in the queue | **5** | "I have paid" claims still to be checked against the bank record |

Payments move by transfer, not through a gateway: card payments need a
registered business and an acquiring contract. A guide claims a tier, the
transfer is found in the bank record, and the account is moved to Pro with the
receipt written in the same operation — so a paid account without a receipt
cannot exist. The plan history keeps the move from Listed to Pro with its date,
which is the upgrade a panel asks to see rather than the state after it.

| Evidence | Where |
| --- | --- |
| 57 screened interviews (37 travellers, 20 guides), hypotheses scored | PMR evidence workbook on the team drive |
| 20 recorded sessions, 13–16 participants, 3 guides | `docs/user-research.md` + Drive folder |
| Accounts, paying guides and the upgrade history | `/api/admin/panel` (admin key) |
| Feedback log — entries from people the recordings do not count | `docs/feedback-log.md` |
| What people say about the app, from inside the app | `/api/admin/panel` — "What people think of the app", and the same line on the account's own row |
| **Live demo anyone can open** | <https://tomiris24.github.io/localeyes/> — the real app in a browser, against the same API and database as the phone build |
| Working MVP, both sides of the marketplace | iOS, Android and web from one codebase; `README.md` for the feature list |
| 184 automated tests, static analysis clean | `flutter test`, `flutter analyze` |
| Usage funnel from the product itself | `GET /api/events/summary` |
| Governance, IP, licences, privacy | `docs/LocalEyes-Assignment-6.pdf` |

---

## 9. Assumptions, and how each one gets checked

| # | Assumption | Current basis | How to validate |
| --- | --- | --- | --- |
| 1 | 400 independent guides in Almaty, 2 000 in Kazakhstan | Estimate | Count Instagram and 2GIS listings for one week; ask the 3 guides interviewed for their network size |
| 2 | $50 per person, 4 per group | Our tour data and interview quotes | Compare 30 published tours across Instagram |
| 3 | 6 bookings per active guide per month | Conservative read of "8–14 paid days" | Measure from our own bookings once live |
| 4 | 12 % monthly churn | Marketplace norm for early supply | Measure cohort retention from month 2 |
| 5 | $150 blended CAC | Planned field acquisition cost | Track cost per onboarded guide against the growth hire's salary |
| 6 | Traveller choice time drops 120 → 10 min | Usability sessions | Time task 1 in the next five sessions and report the median |
| 7 | $200 GTV per booking ($50 × 4 travellers) | Our own tour prices | **Check against the interviews:** travellers report spending a median of $75 per trip on guides and tours, and guides quote $35–180 per tour. If the real basket is nearer $100 than $200, ARPU and LTV halve — this is the number a panel should be given a straight answer on |

Stating these is the point. A model with named assumptions is a model that
can be argued with; a model without them is a slide.

---

---

# Part II — Assignment 6: team, leadership, IP and ethics

An MVP that works is not a company. Three things sink two-founder ventures
long before the market does: a disagreement nobody has a rule for, equity that
was never earned, and intellectual property that turns out to belong to
somebody else. Everything below is either a decision the two of us have taken
or a fact that can be checked in the product repository.

## 10. Founding team: roles and decision governance

### 10.1 Roles and areas of authority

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
section 11.

### 10.2 How a deadlock is broken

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
   clause in section 11.4 applies. Nobody is trapped and the company is not
   frozen.

We keep a **decision log** — a single document with date, decision, owner,
and the 30-day review date. It costs five minutes per decision and it is what
makes "we agreed in September" verifiable.

---

## 11. Equity split and vesting

### 11.1 The split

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

### 11.2 Why 50/50 is safe here

A 50/50 cap table is usually criticised for one reason: corporate deadlock.
We remove that objection rather than skewing the split to 51/49 for the sake
of it:

- domain authority (2.1) means the day-to-day never needs a vote;
- the escalation ladder (2.2) ends in a named tie-breaker;
- the buy-sell clause (3.4) ends a relationship that cannot be repaired.

### 11.3 Vesting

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

### 11.4 Leaver provisions and the buy-sell clause

| Case | Definition | Unvested | Vested |
| --- | --- | --- | --- |
| **Good leaver** | Resignation after honest effort, illness, family reasons | Forfeited, repurchased at nominal | Kept |
| **Bad leaver** | Cause: breach of the PIIA, competing venture, dishonesty, conviction | Forfeited | Company may buy back at the lower of cost and fair value, within 90 days |
| **Terminal deadlock** | 2.2 step 5 | — | Shotgun clause: either founder may name a price per share; the other must either sell at that price or buy at that price within 30 days. The person naming the price cannot name an unfair one, because they may end up on either side of it. |

---

## 12. Hiring discipline — "hire slow"

The MVP is built by the two of us. The next three people are the first ones
we will pay, so each is defined by a **scorecard** before the first interview:
a mission, measurable outcomes, the competencies that predict them, and what
the first 90 days must produce. We hire against the scorecard, not against a
CV and a good conversation.

### 12.1 Hire #1 — Backend / Platform Engineer (first hire, month 1–2)

**Mission.** Make LocalEyes able to take money and stay up: payments,
reliability and the production environment, so the founders can stay on
product and supply.

**Outcomes (12 months).**
1. Payments live end to end — deposit at booking, payout to the guide after
   the tour, refunds — with reconciliation that matches the bank to the day.
2. Production on a managed platform with TLS, backups tested by restore,
   error monitoring and p95 API latency under 400 ms.
3. Routing and basemap migrated off the demo services named in the licence
   audit (section 14.3).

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

### 12.2 Hire #2 — Supply Growth Lead / Guide Community Manager (month 3–4)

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

### 12.3 Hire #3 — Trust & Safety / Operations Specialist (month 6, when volume justifies it)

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

### 12.4 Hiring process (same for all three)

Scorecard → structured screen against the outcomes → a **paid** two-day trial
on a real problem → two reference calls with former managers → offer. No hire
is made on a "good feeling"; no hire is made by one founder alone.

---

## 13. Firing and offboarding discipline — "fire fast"

Firing fast is not firing suddenly. It means the problem is named early,
measured against something objective, and resolved in weeks rather than
quarters.

### 13.1 Objective triggers

A corrective review starts automatically when any of these is true:

- two consecutive months of missed scorecard outcomes, with no external cause
  recorded;
- a 90-day plan missed by more than 30 % on its measurable targets;
- a trust-and-safety or data-protection breach (one is enough);
- repeated unilateral decisions outside the person's area of authority after
  one written warning;
- for a founder: sustained commitment below the agreed hours for a month
  without an agreed reason.

### 13.2 The 30-day corrective review

1. **Day 0** — a written document: what was expected, what happened, the gap,
   the two or three measurable things that must be true in 30 days, and the
   support being offered (time, tools, scope reduction).
2. **Weekly checkpoints** — 30 minutes, written notes, no surprises.
3. **Day 30** — one of two outcomes, in writing: the plan is met and closed,
   or employment ends. There is no third extension; the extension is the
   thing that kills small teams.

A founder gets the same process, run by the other founder, with the advisor
present at day 0 and day 30.

### 13.3 Equity clawback and buy-back

- Unvested equity is forfeited on the last day of employment and repurchased
  at nominal value.
- Vested equity follows the good-leaver / bad-leaver table in section 11.4.
- Options granted to employees follow the same vesting shape, with a 90-day
  post-termination exercise window.
- Any payment stops on the last day; no severance beyond what the labour law
  of Kazakhstan requires, and no silent "consultant" arrangements.

### 13.4 Offboarding checklist (same day)

Access revoked (GitHub, MongoDB Atlas, hosting, domain, Canva, bank);
devices returned; the PIIA re-confirmed in writing, including the assignment
of anything created and the confidentiality obligation; a written handover of
anything only that person knew; the cap table updated and the change
recorded in the decision log.

---

## 14. Intellectual property

### 14.1 Assignment and chain of title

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

### 14.2 What is actually defensible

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

### 14.3 Third-party, open-source and AI audit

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

## 15. Ethics and UX audit

### 15.1 What we found in our own product, and fixed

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
3. **Buttons that did nothing.** Google and Apple sign-in, a share action on
   a tour cover and two settings rows were drawn as live controls and
   answered a tap with "not connected yet", or with nothing at all. A control
   that pretends to work is the same deception as a badge nobody earned, so
   they were removed rather than relabelled; a row that only states a fact no
   longer carries the chevron that claimed it led somewhere.

### 15.2 Standing safeguards

| Risk | Safeguard |
| --- | --- |
| Fake or bought reviews | A review requires a booking of that tour, confirmed by the guide and not yet reviewed, and spends it. The rating is recomputed from reviews; it cannot be written by hand |
| Algorithmic bias | Matching is a transparent overlap of interests the user picked themselves — no model, no inferred attributes, no proxy for ethnicity, gender or income. The reason for a match is shown in words ("you both like coffee and photography") |
| AI hallucination | No generative AI in the product surface. The app shows what guides wrote and what the database holds |
| Dark patterns in billing | A paid tier buys a fixed period and stops on its own: nothing renews automatically, no card is stored, and the end date is on the profile and the plans screen. Money moves by transfer, so a guide stops paying by not paying again. Price and period are on the same screen as the button |
| Safety of a first meeting | Meetups default to a public meeting place, chosen from a list; the local confirms or declines; both sides see the status |
| Pressure selling | No countdown timers, no "3 people are looking at this", no fake scarcity |

---

## 16. Data privacy and security

### 16.1 What we collect and why

| Data | Why | Where |
| --- | --- | --- |
| Name, email, bcrypt password hash | To have an account at all | MongoDB |
| Interests, saved tours and locals | To match and to show your own lists | MongoDB, on the account |
| Booking requests, meetup messages, chat | To let two people arrange a tour | MongoDB |
| Feedback about the app — the text, the optional stars, and the name, address and role of the account that sent it | To hear a complaint inside the product and answer the person who made it | MongoDB, in its own collection; read on the admin page, never shown to a guide |
| Published tours and local profiles | Public inside the app by design | MongoDB |
| Usage events (`tour_viewed`, `booking_requested`, …) with an account id | To see which parts of the app are used | MongoDB; no message text, no email |
| Theme, display name, trip notes | Convenience, never leaves the phone | Device storage |
| Session token | To stay signed in | iOS Keychain / Android Keystore |

### 16.2 Compliance with the Kazakhstan law and GDPR principles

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

### 16.3 Security of what we store

Passwords as bcrypt hashes; JWT session tokens in the device's secure
storage, not in a preferences file; every endpoint that touches account data
checks ownership on the server (a traveller cannot confirm their own booking,
a guide cannot edit another guide's tour, only the local answers their own
meetup requests); uploads limited by type and size.

### 16.4 Known security gaps, owned and scheduled

**Closed while putting the web build online**

Three of the four gaps named here were ours to fix, so we fixed them while
putting the web build online rather than leaving them on a future hire:

| Was | Now |
| --- | --- |
| API over plain HTTP on a laptop | Deployed behind TLS on a managed host; the browser build cannot reach it any other way |
| JWT secret in a local `.env`, falling back to a secret that is in this repository | The hosting platform generates and holds it, and the server **refuses to start** in production without it (`server/src/index.js`) |
| No rate limiting on auth | 20 attempts per IP per 15 minutes on `/api/auth` (`server/src/rate_limit.js`) |
| CORS open to every origin | An allowlist, `ALLOWED_ORIGINS`; open only in local development |

**Still open**

| Gap | Risk | Fix | Owner |
| --- | --- | --- | --- |
| No identity verification | "Verified" means nothing yet | Verification vendor | Hire #3, day 60 |
| Uploaded photographs sit on an ephemeral disk | A restart loses what guides uploaded | Object storage (S3-compatible) | Hire #1, day 30 |
| The rate limiter counts in one process | Several instances would each count separately | Shared store once the API scales past one instance | Hire #1, when it scales |

Stating these is deliberate: a panel or an investor will find them anyway,
and a team that names its own gaps with an owner and a date is more credible
than one that claims there are none.

---

## 17. What is still open before the defense

Closed since this brief was first written:

- **The Drive folder is open** to anyone with the link, as the rubric asks.
- **A link testers can open** — the web build is live at
  <https://tomiris24.github.io/localeyes/>, served by GitHub Pages against the
  API on Render and a MongoDB Atlas cluster. The panel can use the product
  rather than watch a video of it.
- **Instructor name and submission date** are on the title slide.

Still open:

1. **Cut 3 clips of 15–30 seconds** and embed them in the deck: the clearest
   statement of the problem, a guide on lost days, and one moment where a
   tester got stuck.
2. **Per-task usability numbers** from the recordings — the Product Iteration
   Matrix says what changed, not yet how long each task took.
3. **The feedback log** (`docs/feedback-log.md`) — entries from people the
   recordings do not already count; 20 is the baseline, 40 the full mark.
4. **Core product actions.** 32 accounts, but only a handful have opened a tour
   and sent a booking request. Registration alone is not what the rubric calls
   an active user.
5. **Payment artefacts for the three paying guides** — the Kaspi screenshot with
   its transaction id, date and amount, next to the admin-panel row.
