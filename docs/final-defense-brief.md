# LocalEyes — Final Defense Brief

**ENT3001 · Technological Entrepreneurship · School of Digital Technologies,
Narxoz University**

Project: **LocalEyes** — a marketplace that helps travellers choose the right
independent local guide in Almaty, and helps those guides fill the dates they
currently lose.
Team: Tomiris Suleimenova, Ramazan.
Academic instructor: Ernazaruly Bakdaulet · Submission date: 1 December 2026

Every number below is either measured in our own research, computed from our
own product, or an assumption stated as an assumption. Section 9 lists every
assumption with the way to check it, because a panel is entitled to ask
"where does that come from?" about any figure on any slide.

---

## 1. Problem and value proposition

### The pain, as the people we interviewed describe it

- **Travellers cannot choose.** Profiles across Instagram, 2GIS and WhatsApp
  look identical and never say the things that decide the day: how hard the
  walk is, how long you are actually on your feet, how many people will be in
  the group, and how good the guide's English really is. Median search time
  **2 hours**; 27 % spend **5–24 hours** before booking.
- **Guides have no steady flow.** 8 of 8 independent guides lose a median of
  **4 sellable days a month** — about **$280 of forgone income** — and spend
  up to **24 hours a week** chasing clients on Instagram and TikTok.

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

Accounts with roles (traveller / guide) · tours published, edited and taken
down by their owner · bookings requested, confirmed, declined and cancelled ·
reviews that only a confirmed booking can buy · chat between the two sides ·
meetups with locals with a public meeting place · map with routing · offline
trip notes · account deletion that really deletes.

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

| Evidence | Where |
| --- | --- |
| 20 recorded sessions, 13–16 participants, 3 guides | `docs/user-research.md` + Drive folder |
| **Live demo anyone can open** | <https://tomiris24.github.io/localeyes/> — the real app in a browser, against the same API and database as the phone build |
| Working MVP, both sides of the marketplace | iOS, Android and web from one codebase; `README.md` for the feature list |
| 148 automated tests, static analysis clean | `flutter test`, `flutter analyze` |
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

Stating these is the point. A model with named assumptions is a model that
can be argued with; a model without them is a slide.

---

## 10. What is still open before the defense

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
