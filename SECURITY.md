# Security policy · គោលការណ៍សុវត្ថិភាព

## Report a problem · រាយការណ៍បញ្ហា
Use GitHub: this repository → **Security** → **Report a vulnerability** (private).
Do not post links, tokens or locations in public issues.
សូមកុំបង្ហោះតំណ លេខកូដសម្ងាត់ ឬទីតាំង ក្នុង issue សាធារណៈ។

## Links made by CAI · តំណដែល CAI បង្កើត
- A link only **asks**. Nothing is sent until the visitor taps **Allow**, and they can stop at any time.
  តំណគ្រាន់តែសុំ។ គ្មានអ្វីត្រូវបានផ្ញើទេ លុះត្រាតែអ្នកទទួលចុច "យល់ព្រម" ហើយគេឈប់បានគ្រប់ពេល។
- The owner's real formats:
  - `https://khoem-ai.github.io/go/r.html#<32 characters>` (stable)
  - `https://<random>.trycloudflare.com/rq/<32 characters>` (temporary)
- Anything else, a shortener, or a link with `user@` before the address: **do not open it**.
- Check a link: `node security/link-protection/check.mjs --link "<url>"`.
- Run the audit: `node security/link-protection/check.mjs`.
- The raw token is shown once; the server stores only a hash.

## Supported
Only the latest commit on `main`.
