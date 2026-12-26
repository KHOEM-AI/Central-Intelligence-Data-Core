# Link protection · ការពារតំណ

Audits and verifies the location-request links made by CAI (`~/CAI`). Read-only.

## Run
Options: `--cai <dir>` (default `~/CAI`) · `--go <dir>` (default `~/CAI-go`) · `--owner <github name>` (default `khoem-ai`).
Exit code 0 = all good, 1 = a check failed.

## What the audit checks
1. Consent page, in a throw-away CAI server with a temporary database (the real server and real data are never touched):
   CSP with the page's own script hash, no `unsafe-inline`/`unsafe-eval`, no outside script, no framing, `no-referrer`,
   `nosniff`, `no-store`, no email or token inside the page, unknown link = 404, stopped link = 410 and accepts no location,
   the database keeps only a hash of the token.
2. The stable-link redirector files (`r.html`, `current.json`): 32-character token only, trycloudflare.com only, no referrer,
   no outside script, the token is read from the `#` part.
3. The share database and its backup folder are private to the owner.

## What it cannot prove
- A format check proves the shape of a link, not who sent it. Ask the sender if unsure.
- A web page cannot send location when the phone is closed or the screen is off. That is a browser rule.

Rules and background: `CAI/LINK-SAFETY.md`. Reporting: `/SECURITY.md`.
