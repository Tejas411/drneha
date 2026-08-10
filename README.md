# drnehapawaskar.com — site source

Plain HTML/CSS/JS. No build step, no framework, no npm dependency to run or edit this site — everything in this folder is exactly what gets deployed.

```
index.html          the entire page
css/style.css        all styles (design tokens at the top)
js/main.js            mobile menu + analytics click tracking
img/                   processed/compressed images actually used by the site (hero, gallery, OG, icons)
assets/                 original, unprocessed source photos (not deployed — see "Image publishing rule")
favicon.svg / .ico, apple-touch-icon.png, site.webmanifest
robots.txt, sitemap.xml
```

## Previewing locally

Icons are inlined directly in `index.html`, so double-clicking the file and opening it in a browser works. But the Google Maps embed needs a real server, so prefer this over plain file-opening:

```
python -m http.server 8000
```

then open `http://localhost:8000`. (Any static server works — `npx serve` is a fine alternative if you have Node installed; Python was not found on the machine this site was built on, so `npx serve` may be the more reliable option there.)

## Editing content

Everything is in `index.html`, split into clearly commented `<section>` blocks in page order (header → hero → about → services → trust strip → gallery → locations → testimonials → FAQ → footer → mobile sticky bar). Open the file, search for the section you want (e.g. `id="faq"`), and edit the text directly. No template syntax — it's just HTML.

### Placeholder content to replace before you consider the site "final"

These are intentionally left as honest placeholders rather than invented — search `index.html` for each:

- **Domain** — `drnehapawaskar.com` is a placeholder used in the canonical URL, Open Graph tags, and JSON-LD `@id`s. If the real domain differs, find-and-replace it everywhere it appears (`<head>` meta tags, the JSON-LD `<script>` block, `robots.txt`, `sitemap.xml`).
- **Languages spoken** — no confirmed list was provided; the About section shows an "Ask us — details coming soon" chip. Replace with a real chip list (e.g. `<span class="chip">Marathi</span>`) once confirmed.
- **Clinic hours** — not confirmed; the Locations card and footer both show "Call to confirm timings" instead of specific hours. Update both places (and the JSON-LD `MedicalClinic` block, which currently has no `openingHoursSpecification`) once hours are confirmed.
- **Email address** — none was provided, so no email row/icon appears in the footer or JSON-LD. Add one (`footer__row` with `icon-mail`, plus `"email"` in the `Physician` JSON-LD block) if/when available.
- **Testimonials** — one real review (Manjula T.) is live in `#testimonials`. Add more the same way, as additional `.card.testimonial-card` blocks (see `css/style.css`) — never fabricate one.
- **LinkedIn** — icon markup exists but is commented out in the footer (search `LINKEDIN_URL_HERE`) because no verified profile URL was available. Uncomment and fill in once you have it.
- **Medical registration number** — not provided; not currently shown anywhere. Add to the footer/About section if Dr. Pawaskar wants it displayed.

### Image publishing rule

To keep the site fast, **manually resize and compress every image before adding it** — there's no build tool doing this automatically. `process-images.ps1` in this folder is the PowerShell script used to generate everything in `img/` from the original, unprocessed source photos in `assets/` (`assets/drneha-image.jpeg`, `assets/drneha-operating-gallery1.jpg`, `assets/drneha-operating-gallery2.jpg`) — drop new/replacement source photos into `assets/` and re-run or adapt the script to regenerate `img/`. It was written this way because this machine has no Python/ImageMagick available; `System.Drawing` also can't encode `.webp`, so unlike the reference `drsagarkolhe.com` build, images here are `.jpg` only (no `.webp` sibling) — a minor, non-blocking deviation worth revisiting if a webp encoder becomes available.

- Portraits/content photos: resize to their real display width before saving; keep under ~150KB each (hero portrait is 800×1000 ≈ 58KB; gallery photos are 1000×1333 ≈ 120-148KB).
- Open Graph image: exactly 1200×630px, under ~300KB (currently ≈70KB) — composed from the hero portrait (not cropped from a gallery photo) so the link-preview thumbnail actually shows Dr. Pawaskar, not an operating-room shot.

### If the WhatsApp/Facebook link-preview thumbnail looks stale after updating `img/og-image.jpg`

WhatsApp and Facebook cache the `og:image` **per URL**, not per file — so replacing the image on disk doesn't make already-cached shares update, sometimes for days. The `og:image`/`twitter:image` tags in `index.html` use a `?v=2` cache-busting query string for exactly this reason:

- **Whenever `img/og-image.jpg` changes, bump the `?v=` number in both the `og:image` and `twitter:image` `<meta>` tags** in `index.html` — a new URL forces a fresh fetch instead of hitting the stale cache.
- To force an immediate re-scrape of the current URL (helps WhatsApp too, since it shares crawler infrastructure with Facebook in many cases): paste the page URL into [Facebook's Sharing Debugger](https://developers.facebook.com/tools/debug/) and click "Scrape Again".
- There's no public self-serve tool to force WhatsApp specifically to refresh — if the debugger doesn't help, it typically clears on its own within a few days.
- Always set explicit `width`/`height` attributes on new `<img>` tags, and add `loading="lazy"` for anything below the fold (already done for the gallery images).

## Analytics setup (Google Search Console + GA4)

Both are wired into `index.html` with placeholders — nothing will report data until you complete these steps:

1. **Search Console**: go to [search.google.com/search-console](https://search.google.com/search-console), add the real domain as a property, choose the "HTML tag" verification method, and copy the code it gives you into the `<meta name="google-site-verification" content="...">` tag near the top of `<head>` in `index.html`. Once the site is live, submit `sitemap.xml` from within Search Console.
2. **GA4**: create a property at [analytics.google.com](https://analytics.google.com) and get its Measurement ID (looks like `G-XXXXXXXXXX`). Replace `G-XXXXXXXXXX` in **both** places it appears near the bottom of `<head>` in `index.html` (the `<script src=...>` URL and the `gtag('config', ...)` call).
3. Once both are wired up, every Call/WhatsApp button click across the site (header, hero, locations, footer, mobile sticky bar) automatically reports a `contact_click` GA4 event with which method and which section it came from.

## Deployment

Any static host works (Netlify, Vercel, GitHub Pages, Cloudflare Pages, or traditional cPanel hosting) — just upload this folder as-is (the `process-images.ps1` script and the `assets/` folder of original unprocessed source photos don't need to be uploaded, only `img/` and the rest of the site files). Confirm the real domain and DNS cutover as a separate, deliberate step before going live. Make sure whatever host you choose 301-redirects `www.<domain>` to the canonical apex `https://<domain>/`.

## Maintenance note

With no templating, things that appear in multiple places (phone numbers, doctor name) must be hand-edited everywhere they appear if they ever change — grep the whole file rather than trusting a single edit. See `CLAUDE.md` "Duplication points" for the full list.
