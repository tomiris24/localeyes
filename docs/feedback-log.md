# User feedback log

The second half of the empirical evidence, next to the recorded sessions in
`user-research.md`. Forty short pieces of feedback from people who are **not**
the twenty recorded participants — that separation is the whole point of this
file, and it is the first thing a panel checks.

Target: **20 entries is the baseline, 40 is full credit.** 37 are filled —
35 from the screened interviews in the evidence workbook, 2 from people sent the
live web link cold; the rest are numbered and
empty, because an empty row is an honest "not yet" rather than something invented.

Entries 1–35 are discovery interviews, not sessions on the MVP: the people here
were asked about their last real trip and then shown what we had built. None of
them is one of the twenty recorded usability participants, which is the
separation the rubric asks for and the first thing worth saying when the log is
opened.

---

## 1. How an entry is collected

A session takes half an hour; an entry here takes five minutes. The person is
shown the app — the live build at <https://tomiris24.github.io/localeyes/> or a
phone — and asked three questions:

1. What would you use this for, if anything?
2. What is confusing or missing on this screen?
3. What would stop you from booking a guide here?

Rules that keep the entries worth having:

- **Not a usability tester.** Nobody in the register in `user-research.md`
  section 2 appears here. If somebody later sits for a recorded session, their
  entry stays and is marked, rather than being counted twice as two people.
- **Their words, not ours.** The quote column is what they said; the insight
  column is our reading of it. Mixing the two is how a feedback log stops
  being evidence.
- **One entry, one person.** Two people in a conversation are two rows.
- **Consent, briefly.** They are told what the app is, that their words are
  written down, and that they appear as a first name and an initial. Nobody is
  recorded here without being asked.
- **A "no" is an entry.** Somebody who says they would never book a guide
  online is a finding, not a failed attempt.

---

## 2. The log

| # | Date | Person | Role | Channel | What they said (their words) | Insight | What we do about it |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2026-10-05 | T-01 | Traveller | In person | "I went to the Klook app and searched for the right guide." | A marketplace is the habit already; ours has to beat Klook on local facts, not on existing. | Keep the four honest facts as the reason to switch · shipped |
| 2 | 2026-10-05 | T-02 | Traveller | In person | "The power of a true guide lies in what they have access to." | What is sold is access, not a walk — the profile has to show what a guide can get you into. | Backlog: let a guide state what access the tour includes |
| 3 | 2026-10-05 | T-04 | Traveller | In person | "The hardest part was choosing where to go, since I'd already visited some places and needed to agree with my friend." | The decision is often made by a group, not one person. Our DMU slide says this; the product does not help it yet. | Backlog: share a tour with the group before booking |
| 4 | 2026-10-05 | T-06 | Traveller | In person | "There was always a lack of trust when choosing a guide." | Booking through a hotel did not remove the trust problem — a brand in the middle is not the same as a verified person. | Reviews tied to confirmed bookings · shipped |
| 5 | 2026-10-05 | T-09 | Traveller | In person | "I spent half the evening on Instagram and still didn't know if he was real." | The search cost is in verification, not in finding. This is the clearest statement of the problem we have. | Use as the clip 1 candidate for slide 7 |
| 6 | 2026-10-03 | T-11 | Traveller | In person | "I wanted to know more about the person before booking, not just see a rating." | A rating compresses away what a solo traveller actually needs to know. | Guide profile with bio, languages, years guiding · shipped |
| 7 | 2026-10-03 | T-12 | Traveller | In person | "The tour was good, but with 20 people it felt more like a standard excursion." | Group size decides the experience and is almost never stated before booking. | Real group size is a required field on a tour · shipped |
| 8 | 2026-10-04 | T-14 | Traveller | Online | "I wanted something local, but it was difficult to know how local the experience would actually be." | "Local" in a description means nothing; it has to be shown by what the tour does. | Backlog: a tour states what makes it not a standard route |
| 9 | 2026-10-04 | T-15 | Traveller | Online | "The language information should be clearer before booking." | Written English and spoken English are different, and the profile claimed only the first. | Guide's own language level is a required field · shipped |
| 10 | 2026-10-04 | T-17 | Traveller | In person | "There were too many profiles, but none of them made it obvious who was right for me." | The problem is not supply, it is comparison. Exactly what the match questions are for. | Three-question match · shipped |
| 11 | 2026-10-04 | T-18 | Traveller | In person | "It was hard to understand whether I was paying for a better guide or just a more expensive one." | Price alone is not a quality signal when the tours are described differently. | Price on the tour next to the same four facts · shipped |
| 12 | 2026-10-05 | T-19 | Traveller | Online | "It would have been better if they had taken fewer people — it was apparent they were struggling to cope." | Group size again, from the other side: too large and the guide cannot deliver. | Group size is capped by the guide on the tour · shipped |
| 13 | 2026-10-04 | T-20 | Traveller | In person | "Some profiles looked perfect, but I couldn't tell if the person was actually still guiding." | A dead profile is indistinguishable from a live one on social media. | Published dates make an active guide visible · shipped |
| 14 | 2026-10-04 | T-21 | Traveller | In person | "The price was good, but everyone in the group wanted a different experience." | Cheap shared tours mix incompatible expectations. | Backlog: what the tour is for, stated on the card |
| 15 | 2026-10-04 | T-22 | Traveller | In person | "I didn't know how much walking there would be until the tour started." | The highest pain score in the sample, and the single fact a photo can never carry. | Difficulty and time on your feet are required fields · shipped |
| 16 | 2026-10-04 | T-24 | Traveller | In person | "The children don't follow an itinerary just because we booked one." | Families need a guide who can change the route, which is a trait of the person, not the tour. | Backlog: flexibility stated on the guide profile |
| 17 | 2026-10-06 | T-26 | Traveller | In person | "I found the guide in a few minutes on GetYourGuide, so I don't think I would need another platform." | A straight rejection, and the honest competitive answer: where an existing marketplace works, we are not needed. | Rejected — recorded as a limit of the beachhead |
| 18 | 2026-10-05 | T-28 | Traveller | In person | "I wanted someone local, but I didn't know which guide I could trust." | Different people recommended different guides, and none of the recommendations were checkable. | Reviews only from confirmed bookings · shipped |
| 19 | 2026-10-05 | T-29 | Traveller | In person | "I would join another free walking tour before paying for a private guide." | Free walking tours are the real competitor for the budget end, not other apps. | Rejected — the beachhead is travellers who already pay |
| 20 | 2026-10-05 | T-31 | Traveller | In person | "I found several guides through TikTok. It took some time, but I liked choosing based on their content." | Discovery through content is enjoyable; the pain starts after, at verification and coordination. | Keep discovery light, win on what happens next |
| 21 | 2026-10-06 | T-34 | Traveller | In person | "The reviews helped, but I still wasn't sure what the real experience would be like." | Photos on Instagram are marketing; the traveller wanted something recent and unstaged. | Backlog: photos attached to completed bookings |
| 22 | 2026-10-04 | T-35 | Traveller | In person | "I spent a lot of time saving places, but I still didn't know which ones were actually good." | Self-planning does not remove the problem, it moves it to the places. | Guide picks on the feed · shipped |
| 23 | 2026-10-08 | T-36 | Traveller | Online | "We mostly wanted someone who could show us the city without making the whole trip feel like a tour." | There is demand for a local to spend time with, not a guided tour. That is the meetups half of the product. | Meetups with locals · shipped |
| 24 | 2026-10-08 | T-37 | Traveller | Online | "I think I would like to see everything in one place." | Nervous about meeting a guide alone, so she picked a busy public place herself. | Meetups default to a public meeting point · shipped |
| 25 | 2026-10-05 | G-01 | Guide | In person | "It's very difficult with Chinese people because of the language barrier." | Language mismatch costs the guide the booking and the traveller the day. | Language level on both the tour and the profile · shipped |
| 26 | 2026-10-05 | G-07 | Guide | In person | "Last month was not seasonal, so there was almost no work." | Seasonality is the guide's real enemy; idle days cluster, they do not spread. | Backlog: fill the quiet weeks first in the feed |
| 27 | 2026-10-05 | G-08 | Guide | In person | "There were days when I was completely free and wanted to work, but I didn't have any bookings." | The lost-days line, stated plainly. Agencies pass on little about the client. | Guides publish their own dates · shipped · clip 2 candidate |
| 28 | 2026-10-05 | G-09 | Guide | In person | "I don't need 50,000 followers. I need people who are actually looking for the type of tours I offer." | Reach is not the guide's problem; relevance is. Matching beats marketing. | Match by interests, not by audience size · shipped |
| 29 | 2026-10-04 | G-10 | Guide | In person | "The problem with food tours is that people ask a lot of questions before booking." | Pre-booking questions are unpaid work caused by a thin listing. | Required facts cut the question load · shipped |
| 30 | 2026-10-04 | G-11 | Guide | In person | "Sometimes the problem isn't that the guide is bad. The tour just isn't suitable for that particular person." | Mis-match, not bad service, is what produces a bad review. | Match questions before the booking request · shipped |
| 31 | 2026-10-04 | G-12 | Guide | In person | "People choose me because of the photos, but sometimes they don't understand that the experience is also a tour." | Expectation management is a listing problem. | Backlog: what this tour is and is not |
| 32 | 2026-10-04 | G-13 | Guide | In person | "I need to know the plan before the trip. Changing everything halfway is difficult when you are also the driver." | For long-distance tours a route change is a safety and fuel problem, not a favour. | Itinerary agreed on the tour, not in chat · shipped |
| 33 | 2026-10-04 | G-14 | Guide | In person | "I don't have a problem talking to tourists. The difficult part is not knowing when the next booking will come." | Supply-side churn starts with unpredictability, which is what the calendar answers. | Booking requests with confirm or decline · shipped |
| 34 | 2026-10-04 | G-15 | Guide | In person | "I want to know at least a little about the person before I meet them alone." | Trust runs both ways; the guide is also meeting a stranger. | Backlog: traveller profile visible on a request |
| 35 | 2026-10-08 | G-20 | Guide | In person | "I need to know who I am taking before I agree to the tour." | Second guide asking for the same thing — the two-sided trust gap is real. | Backlog: same as above, raise the priority |
| 36 | 2026-12-04 | Inkar | Traveller | Telegram, live web demo | "Мне нравится приложение, очень удобное, понятный интерфейс." | First reaction to the web build is that it is legible without help — but it is praise, not a finding. | Noted; no action |
| 37 | 2026-12-04 | TG-02 | Traveller | Telegram, live web demo | "The app doesn't have any onboarding yet … several key features (Become a local, Places locals love, Guide picks, Trip notes, Catalog) are hidden behind the '+' button, so without hints many users may never find them. The map screen uses a light theme while the rest of the app is dark … on desktop the content sits in a narrow column while the bottom navigation stretches across the full width." | Four unprompted usability defects from someone who opened the link cold: no onboarding, discovery hidden behind "+", the map breaks the dark theme, and the desktop layout is unbalanced. The praise in the same message is worth less than this list. | Backlog, in this order: surface the "+" features · map in the app's own theme · desktop width · a 2–3 screen intro |
| 38 |  |  |  |  |  |  |  |
| 39 |  |  |  |  |  |  |  |
| 40 |  |  |  |  |  |  |  |

**Person** — the interview id from the evidence workbook (`T-xx` travellers,
`G-xx` guides), which is how participants are identified everywhere in this
project. The workbook row carries the date, the interviewer and the recording,
so any line here can be traced back to the person who said it.
**Role** — traveller, guide, or neither (a local who is neither is still useful).
**Channel** — in person, WhatsApp, Instagram, university, hostel, form.
**What we do about it** — shipped / backlog / rejected, with a reason when rejected.

---

## 3. What the entries add up to

To be written once there are enough rows to be worth counting — themes with
their denominators, in the same style as `user-research.md` section 3:

| Theme | How many said it | Of how many asked |
| --- | --- | --- |
|  |  |  |

Three or four themes, each with the number behind it. A theme mentioned twice
is named as such rather than promoted to a finding.

---

## 4. Count

| | Collected | Target |
| --- | --- | --- |
| Entries | 37 | 40 |
| Of which travellers | 26 |  |
| Of which guides | 11 |  |
| Overlap with the recorded sessions | 0 | 0 |

The last row is the one to keep at zero: every entry here is a person the
recordings do not already count.
