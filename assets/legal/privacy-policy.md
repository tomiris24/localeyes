# Privacy Policy

LocalEyes, Narxoz University capstone project, Almaty, Kazakhstan.
Last updated: 12 December 2026. Questions: privacy@localeyes.kz

**This build.** LocalEyes currently runs entirely on your phone. There is no
server: the demo data ships with the app, and everything you create is stored
on the device and goes nowhere else. The sections below describe what is kept
and why — in this build, "we keep" means "the app stores on your phone".

## What this is

LocalEyes connects travellers with local guides and residents of Almaty. To
do that we keep a small amount of information about you. This page says
exactly what, why, who can see it, and how to get rid of it.

## What we keep on our server

- **Your account** — name, email address and the password. In this build
  both stay on the phone; a hosted version keeps the password only as a
  bcrypt hash that nobody can read back. The address is used
  for three things and nothing else: signing you in — including the one-time
  code we send if you forget your password — telling your payment apart from
  somebody else's when it arrives as a transfer, and writing to you about that
  payment if something does not add up. We send no newsletters
  and never pass the address to anyone else; other users of the app never see
  it.
- **Your preferences** — the interests you pick and the tours and people you
  bookmark.
- **What you send to other people** — booking requests (tour, date, number of
  travellers) and "let's meet" messages. The person you send them to reads
  them; nobody else does.
- **What you publish** — a tour, if you are a guide, or a "meet a local"
  profile, including anything you write in it. These are public inside the
  app by design.
- **Usage events** — short labels such as `tour_viewed` or
  `booking_requested`, with your account id. No message text and no email
  address. We use them to see which parts of the app are used.

## What stays on your phone only

The appearance setting and your trip notes are stored on
the device and never sent to us. The session token lives in the iOS Keychain
/ Android Keystore, not in an ordinary preferences file.

## Why we are allowed to keep it

You give consent when you create the account, by accepting the terms and this
policy — that consent is recorded with a timestamp. Everything listed above is
needed to run the service you asked for. We do not sell data, we do not run
advertising, and we do not profile you beyond matching interests you chose
yourself.

## Other services the app talks to

- **Esri ArcGIS** basemap tiles and **OSRM** routing draw the map and the
  route through the places you pick. They receive map coordinates, never your
  name or your account.
- **Fake Store API** supplies the demo gear catalogue. It receives nothing
  about you.

## Keeping it safe

Passwords are hashed with bcrypt. Every request that touches your data is
checked against your session token on the server, so one account cannot read
or change another's. The session token is kept in the phone's secure storage.

Known limitation while this is a student project: the development server runs
over HTTP on a laptop. Before any public release the API has to be served over
TLS, with the JWT secret held outside the repository.

## Your rights, and how to use them

Under the Law of the Republic of Kazakhstan "On Personal Data and Their
Protection" and the principles of the GDPR you can:

- **See** what we hold — the profile screen shows all of it;
- **Correct** it — name, interests and anything you published are editable in
  the app;
- **Delete** it — *Profile → Privacy and data → Delete my account* removes
  your account, your bookmarks, your bookings, your messages, your published
  tours and your usage events immediately and permanently. Nothing is kept
  "just in case";
- **Withdraw consent** — deleting the account is the withdrawal.

## Children

LocalEyes is for people aged 16 and over.

## Changes

If this policy changes, the new version appears here and, for anything that
affects what we collect, you are asked to accept it again.
