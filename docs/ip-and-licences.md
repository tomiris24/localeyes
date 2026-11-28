# IP ownership and chain of title

What the venture owns, how it came to own it, and what is still a signature
away. This is the paper trail behind the one-line claim "the startup owns its
IP".

## What the venture owns

| Asset | What it is | How it is protected |
| --- | --- | --- |
| Source code | Flutter client and Node/Express API in this repository | Copyright on creation; `LICENSE` keeps it proprietary; assignment by the founders (below) |
| UI and design system | Screens, the dark/light palette, the component set in `lib/core/app_theme.dart` | Copyright; the design files in `design/` are part of the same assignment |
| Brand | The name **LocalEyes** and the wordmark | Trademark application — classes 39 (travel arrangement) and 42 (software) — to be filed with the National Institute of Intellectual Property of Kazakhstan |
| Data | Guide and local profiles, the honest-facts schema (difficulty, walking time, real group size, language level), reviews collected after a tour | Trade secret: it is the dataset competitors do not have, kept behind the API and never exported |
| Matching logic | How a traveller's interests are matched to a local, and the facts a tour must declare | Trade secret rather than patent: a small algorithm like this is cheap to work around and expensive to patent |

## Chain of title

1. **Founders.** Each founder signs a Proprietary Information and Inventions
   Agreement (PIIA) assigning everything created for LocalEyes — code,
   designs, copy, datasets — to the entity, from the first commit onwards.
2. **Contractors and interns.** No work starts before a work-for-hire contract
   with an explicit assignment clause and a confidentiality clause. A
   contractor without a signed assignment keeps their copyright by default
   under Kazakhstan law, which is exactly the gap due diligence looks for.
3. **Repository.** Commits are made from accounts tied to named founders, so
   authorship of every file can be traced.

## Filing timeline

| When | What |
| --- | --- |
| Before the first paying customer | PIIAs signed by all founders; trademark application filed |
| Within 3 months | Work-for-hire templates in place for the first hires; licence audit (`third-party-licences.md`) re-checked |
| Before any investment round | Trademark registration followed through; dataset and matching rules documented as trade secrets with access control |

## What we deliberately do not do

No patent filing. The defensible position here is the dataset of verified
local guides and the reviews attached to real bookings — not an algorithm.
Patents would cost more than they would protect at this stage.
