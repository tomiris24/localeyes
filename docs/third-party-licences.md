# Third-party licence audit

Everything the app ships with or calls, what it is allowed to do, and what has
to change before LocalEyes can be sold. Checked on 23 November 2026 against
the versions in `pubspec.lock` and `server/package-lock.json`.

## Code we bundle

| Component | Licence | Commercial use | Obligation |
| --- | --- | --- | --- |
| Flutter SDK | BSD-3-Clause | Yes | Keep the notice |
| `provider`, `cupertino_icons` | MIT | Yes | Keep the notice |
| `flutter_map`, `flutter_secure_storage`, `http`, `shared_preferences` | BSD-3-Clause | Yes | Keep the notice |
| `latlong2` | Apache-2.0 | Yes | Keep the notice and the NOTICE file |
| `express`, `mongoose`, `cors`, `jsonwebtoken` | MIT | Yes | Keep the notice |
| `dotenv` | BSD-2-Clause | Yes | Keep the notice |
| `bcryptjs` | BSD-3-Clause | Yes | Keep the notice |
| MongoDB Community Server | SSPL-1.0 | Yes, as a database we run | Only restrictive if we offered MongoDB *itself* as a service; using Atlas avoids the question entirely |

**No copyleft in the app binary.** Nothing we link is GPL or AGPL, so the
client and the server can stay closed-source. The one licence worth naming at
a due-diligence meeting is MongoDB's SSPL, and the standard answer — "we use a
managed Atlas cluster" — closes it.

## Fonts and photographs

| Asset | Licence | Obligation |
| --- | --- | --- |
| Plus Jakarta Sans (`assets/fonts/`) | SIL OFL 1.1 | Ship the licence file — it is in that folder; the font may not be sold on its own |
| Tour photographs (`assets/images/`) | Wikimedia Commons: CC0, CC BY-SA 3.0 and CC BY-SA 4.0 | Attribution is carried per photo in `imageCredit` and shown on the tour screen. **CC BY-SA is share-alike for the image itself** — fine as an illustration, but these are placeholders and should be replaced by photographs the guides own before launch |

## Services the app calls

| Service | Terms | Verdict |
| --- | --- | --- |
| Esri ArcGIS basemap tiles | Esri Terms of Use; attribution shown on the map | Free tier is for evaluation. A commercial release needs an ArcGIS plan, or a swap to MapTiler / self-hosted OpenStreetMap tiles |
| OSRM demo server (`router.project-osrm.org`) | Demo instance, explicitly **not for production use** | Must be replaced before launch: self-host OSRM or buy routing (Mapbox, HERE, Google) |
| Fake Store API | Free demo data | Placeholder for the gear catalogue — replaced by real inventory or dropped |

Nothing personal is sent to any of them: the map services receive
coordinates, the store API receives nothing about the user.

## AI-generated content

Parts of the code and the copy in this repository were written with an AI
coding assistant, reviewed and edited by the founders before being committed.
Under both Anthropic's terms and current Kazakhstan practice the output
belongs to the person who commissioned it, and the repository contains no
model weights, no third-party training data and no generated images.

## What has to change before selling

1. Replace the OSRM demo server — it is the one hard blocker.
2. Move to a paid or self-hosted basemap.
3. Replace placeholder photographs with ones the guides own, or licence them.
4. Keep this file updated whenever a dependency is added — it is the answer to
   "what is in your stack?" at any investor meeting.
