# Defense checklist

Everything that has to exist on the day, where it lives, and what is still
missing. Written for ISC 2, which runs under the same format and the same
100-point rubric as the final exam.

**Assignment 6 and the final are defended together, as one**, with one deck and
one brief for both. That is why governance is slide 12 of the defense deck and
Part II of the brief: the rubric gives 10 points for a deck covering the 10×
value proposition, the unit economics *and* Assignment 6 governance, and 12
slides is the top of the allowed range.

---

## 1. What to upload to Canvas

| # | File | Format | State |
| --- | --- | --- | --- |
| 1 | `docs/LocalEyes-Final-Defense-deck.pptx` | **PPTX, not PDF** — embedded video clips do not survive a PDF export | 12 slides: the pitch plus governance on slide 12. Clips not embedded yet |
| 2 | `docs/LocalEyes-Defense-Brief.pdf` | PDF report | One report for both: sections 1–9 are the defense, 10–16 are Assignment 6 |

**Two files, and they cover both deliverables.** Assignment 6 and the final are
defended together, so there is no separate governance deck or governance report
to upload.

Superseded, kept only as sources — do not upload:
`LocalEyes-Final-Defense-Brief.pdf` and `LocalEyes-Assignment-6.pdf` (their
content is inside the combined brief), and `LocalEyes-Assignment-6-deck.pptx`
(its content is slide 12). Worth deleting the two stale PDFs so the wrong file
cannot be picked by mistake.

The brief is built from `final-defense-brief.md` with
`python docs/md2pdf.py docs/final-defense-brief.md docs/LocalEyes-Defense-Brief.pdf`.
It does not rebuild itself: edit the markdown, rebuild, then upload. The
governance half also lives in `assignment-6-governance.md`, which is the source
it was merged from — change one and re-merge, or they drift apart.

## 2. Links that have to be open before the panel sees them

| Link | What it is | State |
| --- | --- | --- |
| <https://tomiris24.github.io/localeyes/> | The live app, same API and database as the phone build | Open. First load after an idle hour takes about a minute: the free Render service sleeps |
| Drive folder with the raw recordings | Required by the rubric, link on slide 7 | Open to anyone with the link |
| `/api/admin/panel?key=…` | Accounts, paying guides, plan history | **Do not put the key on a slide.** Screenshot it instead |

## 3. Where the rubric stands

| Block | Max | Where we are |
| --- | --- | --- |
| Usability video proof & feedback log | 40 | 20 recordings ✓ · lengths not stated · feedback log 35 of 40 entries ✓ (baseline passed) · clips not embedded |
| Market attraction & paid conversion | 40 | 32 accounts ✓ · 5 returning ✓ · 3 paying guides = baseline credit (10+ for full) · core actions thin |
| Pitch deck, governance & delivery | 10 | 12 slides, 7–10 minutes, governance on slide 12 ✓ |
| Defense timing & iteration | 10 | Full credit for a complete defense at ISC 2 |

## 4. What is left, in the order it pays off

1. **Feedback log** — `docs/feedback-log.md` holds 35 entries from the evidence
   workbook; five rows are still empty. Entries must come from people who are
   not in the recording register.
2. **Three clips of 15–30 seconds**, embedded in slide 7 where the placeholders
   are: the problem stated plainly, a guide on lost days, a tester getting stuck.
3. **Payment artefacts** for the three paying guides: the Kaspi screenshot with
   transaction id, date and amount, beside the admin-panel row. Payments from
   team members or relatives are disqualified.
4. **The five claims in the queue** — match them against the bank record and
   approve or decline. Approving the real ones brings paying guides to 8.
5. **Core actions.** Registration is not what the rubric calls an active user:
   get a dozen accounts to open a tour and send a booking request.
6. **Register columns** in `docs/user-research.md`: length of every recording
   (three minutes is the minimum), participant, key finding.
7. **The two unregistered files** in the Drive folder: register them or move
   them out.

## 5. Seven to ten minutes, by slide

| Slide | Minutes | What is said |
| --- | --- | --- |
| 1 Title | 0:15 | Name, team, one sentence on what it is |
| 2 Problem | 1:15 | Both sides lose; the numbers with their denominators |
| 3 Value proposition | 1:00 | As-Is vs To-Be, 120 min → 10 min |
| 4 Market | 0:45 | Bottom-up from one booking, SOM is the number we live on |
| 5 DMU | 0:45 | Who pays, who blocks |
| 6 MVP | 1:30 | Live demo: open the feed, a tour, a booking request |
| 7 Usability proof | 1:00 | 20 recordings, play one clip |
| 8 Traction | 1:00 | 32 accounts, 5 returning, 3 paying — and how a payment is proved |
| 9 Product iteration | 0:45 | You said → we shipped |
| 10 Business model | 0:45 | Value metric is a confirmed booking |
| 11 Unit economics | 0:50 | LTV/CAC 6.0×, payback 1.4 months, and the sensitivity |
| 12 Governance | 0:40 | Two founders, 50/50 on 4-year vesting, three scorecarded hires, IP assigned, two dark patterns removed |

The demo is the part that overruns. Open the app before the pitch starts so the
sleeping service is already awake.

## 6. The questions that get asked, and the short answers

- **How is it 10× better?** Time, measured: two hours of searching becomes ten
  minutes, because the four facts that decide the day are on every card.
- **Who is the economic buyer, who blocks?** The traveller paying for the group,
  or HR for a corporate group. The blocker is the guide's tax status and, for
  companies, finance needing an invoice from a legal entity.
- **What is the value metric?** A confirmed booking. Never a seat, never a listing.
- **How do you know a payment is real?** It is matched by hand against the bank
  record before the account moves, and the receipt is written in the same
  operation as the plan. The plan history keeps the upgrade with its date.
- **What breaks the model?** Guide churn, not traveller acquisition. At 24 %
  churn and $300 CAC the ratio falls to 1.5×, which is why the first hire is
  supply-side with a churn target.
- **How many guides said it?** Three of the recorded participants are guides.
  That asymmetry is named in the research file rather than hidden.
