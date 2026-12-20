# drnehapawaskar.com - site source

Plain HTML/CSS/JS. No build step, no framework, no npm dependency to run or edit this site - everything in this folder is exactly what gets deployed.

```
index.html          the main page
about.html, contact.html, terms.html   inner pages, linked from every footer
css/style.css        all styles (design tokens at the top)
js/main.js            mobile menu + analytics click tracking
js/webmcp.js          tools for AI agents running in the visitor's browser (WebMCP)
img/                   processed/compressed images actually used by the site (hero, gallery, OG, icons)
assets/                 original, unprocessed source photos (not served - see "Image publishing rule")
favicon.svg / .ico, apple-touch-icon.png, site.webmanifest
robots.txt, sitemap.xml
llms.txt, index.md     summary + Markdown copy of the homepage, for AI agents
.htaccess             Hostinger server config (see Deployment)
```

## Previewing locally

Icons are inlined directly in each page, so double-clicking a file and opening it in a browser works. But the Google Maps embed needs a real server, so prefer this over plain file-opening:

```
python -m http.server 8000
```

then open `http://localhost:8000`. (Any static server works - `npx serve` is a fine alternative if you have Node installed.)

Links to the inner pages use clean addresses (`/about`, `/contact`, `/terms`), which only the live server's `.htaccess` understands. With `python -m http.server`, open them as `/about.html` etc. instead; `npx serve` handles clean addresses on its own. Nothing in `.htaccess` (redirects, Markdown for agents, Link header) runs locally - check those on the live site after pushing.

## Editing content

Almost everything is in `index.html`, split into clearly commented `<section>` blocks in page order (header → hero → about → services → trust strip → gallery → locations → testimonials → FAQ → footer → mobile sticky bar). Open the file, search for the section you want (e.g. `id="faq"`), and edit the text directly. No template syntax - it's just HTML.

`about.html`, `contact.html` and `terms.html` each carry their own copy of the header, footer and mobile sticky bar. If you change one of those on the homepage, make the same change in the other three files.

### Placeholder content to replace before you consider the site "final"

These are intentionally left as honest placeholders rather than invented - search for each:

- **Clinic hours** - not confirmed; the Locations cards, the footer and the contact page all show "Call to confirm timings" instead of specific hours. Her Google Business Profile currently lists 9 AM-5 PM every day; once real hours are confirmed, update those places, `index.md`, `llms.txt`, and add `openingHoursSpecification` to each `MedicalClinic` in the JSON-LD block in `index.html` (the AI-agent tools in `js/webmcp.js` pick them up from there automatically).
- **Email address** - none was provided, so no email row/icon appears anywhere. Add one (`footer__row` with an `icon-mail` symbol, plus `"email"` in the `Physician` JSON-LD node and its `contactPoint`) if/when available, on every page and in `index.md`.
- **Testimonials** - one real review (Manjula T.) is live in `#testimonials`. Add more the same way, as additional `.card.testimonial-card` blocks (see `css/style.css`) - never fabricate one.
- **LinkedIn** - icon markup exists but is commented out in the footer (search `LINKEDIN_URL_HERE`) because no verified profile URL was available. Uncomment and fill in once you have it.
- **More profile links for AI agents and Google (`sameAs`)** - her Google Business Profile is already listed in the `"sameAs"` array of the Physician node in `index.html`'s JSON-LD. Add other real profile URLs there as they're confirmed (Practo, LinkedIn, hospital pages).
- **Terms & privacy page** - `terms.html` was written from what the site actually does, but it has not been reviewed by a lawyer (search `LEGAL_REVIEW`). Get it checked, and bump its "Last updated" date whenever it changes.
- **Medical registration number** - not provided; not currently shown anywhere. Add to the footer/About section if Dr. Pawaskar wants it displayed.

### Pages and files that repeat homepage facts

Phone numbers, the clinic list and the FAQ are repeated in `about.html`, `contact.html`, `terms.html`, `index.md` and `llms.txt`. When a fact changes, use find-in-files across the whole folder. `index.md` is the Markdown copy AI agents read, so keep it matching `index.html`. `js/webmcp.js` needs no edits: it reads the JSON-LD block in `index.html`.

### Image publishing rule

To keep the site fast, **manually resize and compress every image before adding it** - there's no build tool doing this automatically. `process-images.ps1` in this folder is the PowerShell script used to generate everything in `img/` from the original, unprocessed source photos in `assets/` (`assets/drneha-image.jpeg`, `assets/drneha-operating-gallery1.jpg`, `assets/drneha-operating-gallery2.jpg`) - drop new/replacement source photos into `assets/` and re-run or adapt the script to regenerate `img/`. It uses `System.Drawing`, which can't encode `.webp`, so unlike the reference `drsagarkolhe.com` build, images here are `.jpg` only (no `.webp` sibling) - a minor, non-blocking deviation worth revisiting if a webp encoder becomes available.

- Portraits/content photos: resize to their real display width before saving; keep under ~150KB each (hero portrait is 800×1000 ≈ 58KB; gallery photos are 1000×1333 ≈ 120-148KB).
- Open Graph image: exactly 1200×630px, under ~300KB (currently ≈70KB) - composed from the hero portrait (not cropped from a gallery photo) so the link-preview thumbnail actually shows Dr. Pawaskar, not an operating-room shot.

### If the WhatsApp/Facebook link-preview thumbnail looks stale after updating `img/og-image.jpg`

WhatsApp and Facebook cache the `og:image` **per URL**, not per file - so replacing the image on disk doesn't make already-cached shares update, sometimes for days. The `og:image`/`twitter:image` tags use a `?v=3` cache-busting query string for exactly this reason:

- **Whenever `img/og-image.jpg` changes, bump the `?v=` number in the `og:image` (and, on the homepage, `twitter:image`) `<meta>` tags** in every `.html` file - a new URL forces a fresh fetch instead of hitting the stale cache.
- To force an immediate re-scrape of the current URL (helps WhatsApp too, since it shares crawler infrastructure with Facebook in many cases): paste the page URL into [Facebook's Sharing Debugger](https://developers.facebook.com/tools/debug/) and click "Scrape Again".
- There's no public self-serve tool to force WhatsApp specifically to refresh - if the debugger doesn't help, it typically clears on its own within a few days.
- Always set explicit `width`/`height` attributes on new `<img>` tags, and add `loading="lazy"` for anything below the fold (already done for the gallery images).

## Analytics setup (Google Search Console + GA4)

**GA4 is live** with Measurement ID `G-15GHFZD23F` (in every `.html` file). Search Console still has a placeholder - step 1 below is still to do.

1. **Search Console**: go to [search.google.com/search-console](https://search.google.com/search-console), add `drnehapawaskar.com` as a property, choose the "HTML tag" verification method, and copy the code it gives you into the `<meta name="google-site-verification" content="...">` tag near the top of `<head>` in `index.html`. Then submit `sitemap.xml` from within Search Console.
2. **GA4** (done): the Measurement ID `G-15GHFZD23F` appears in **both** places near the bottom of `<head>` (the `<script src=...>` URL and the `gtag('config', ...)` call), in **every** `.html` file: `index.html`, `about.html`, `contact.html` and `terms.html`. If the property ever changes, replace it in all eight places, and copy the snippet into any new page.
3. Every Call/WhatsApp button click across the site (header, hero, locations, footer, mobile sticky bar, about/contact pages) automatically reports a `contact_click` GA4 event with which method and which section it came from.

## Deployment

The live site is on **Hostinger** web hosting, deployed from this GitHub repo: pushing to `master` updates https://drnehapawaskar.com within a few minutes.

The one Hostinger-specific file is **`.htaccess`**, which the server reads on every request. It:
- redirects `www.drnehapawaskar.com` to `https://drnehapawaskar.com/` (HTTP→HTTPS is already done by Hostinger);
- serves `about.html` at `/about` (same for contact and terms) and redirects the `.html` addresses there;
- returns `index.md` instead of the homepage when an AI agent asks for Markdown (`Accept: text/markdown`), while browsers still get `index.html`;
- adds a `Link` header on the homepage pointing at `index.md` and `llms.txt`;
- blocks files that are in the repo but aren't site pages: `CLAUDE.md`, `README.md`, the planning notes, `website_content.txt`, `process-images.ps1`, `assets/` and `.claude/`.

**A typo in `.htaccess` makes the whole site return an error (HTTP 500).** After any change to it, push and check the live site straight away; if it's broken, revert the commit and push again.

To check after deploying (PowerShell - note `curl.exe`, not `curl`):

```
curl.exe -sI https://drnehapawaskar.com/
curl.exe -s -H "Accept: text/markdown" https://drnehapawaskar.com/
curl.exe -sI https://drnehapawaskar.com/about
curl.exe -s -o NUL -w "%{http_code}" https://drnehapawaskar.com/CLAUDE.md
```

The first should include a `Link:` line, the second should print Markdown, the third should return `200`, the last `403`.

## Maintenance note

With no templating, things that appear in multiple places (phone numbers, doctor name, clinic list) must be hand-edited everywhere they appear if they ever change - grep the whole folder rather than trusting a single edit. See `CLAUDE.md` "Duplication points" for the full list.
