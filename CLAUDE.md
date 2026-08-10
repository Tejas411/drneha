# CLAUDE.md — drnehapawaskar.com

Architectural reference for this project. Read this before making changes so edits
stay consistent with how the site is actually built — this is a hand-authored static
site with no build step, so consistency has to come from following the existing
patterns, not from tooling enforcing them.

## What this project is

A single-page marketing/info site for Dr. Neha Pawaskar (consultant ophthalmologist &
cataract/phaco surgery specialist, consulting at Pandit Deendayal Upadhyay Hospital,
Lanja, Ratnagiri district). Plain HTML/CSS/JS. No framework, no bundler, no
package.json, no build step — what's in this folder is exactly what gets deployed to
a static host.

Built as a sister site to `../drsagar/` (drsagarkolhe.com), reusing its architecture
and CSS component system with a new, deliberately distinct brand palette (cool blue +
warm coral, vs. the reference site's navy + teal) and one new section (`#gallery`)
that the reference site doesn't have.

## File map

```
index.html          the entire page — all content lives here, in commented <section> blocks
css/style.css        all styles; design tokens declared at the top under :root
js/main.js           mobile nav toggle, footer year, GA4 click tracking — copied unmodified from the reference build, fully generic
img/                 processed/compressed images the site actually references (hero, 2 gallery photos, OG image, app icons)
assets/              original, unprocessed source photos — not deployed, input only for process-images.ps1
favicon.svg / .ico, apple-touch-icon.png, site.webmanifest
robots.txt, sitemap.xml
process-images.ps1   one-off script that reads assets/ and generates everything in img/ — re-run/adapt if new source photos are added to assets/
README.md            editing/deployment instructions for a human maintainer
```

There is intentionally no templating engine, no includes, no CMS. Everything that
appears in more than one place (phone numbers, doctor name) is duplicated by hand
across `index.html` — see "Duplication points" below before editing shared facts.

## Page structure (index.html)

Sections appear in this order, each wrapped in `<!-- ===== NAME ===== -->` /
`<!-- ===== END NAME ===== -->` comments (header/footer) or just a section-opening
comment (everything else). Find a section by searching its `id`:

| Order | `id` | Content |
|---|---|---|
| 1 | site header (no id, `class="site-header"`) | Brand name/credentials, primary nav, header Call/WhatsApp CTAs, mobile nav drawer |
| 2 | `#hero` (via `<main id="main">`) | Tagline, H1, credentials, bio, CTAs, credibility strip, portrait |
| 3 | `#about` | Long bio, education timeline, languages (placeholder — unconfirmed) |
| 4 | `#services` | 8 service cards, each with its own `id` (e.g. `#service-cataract-phaco-surgery`) |
| 5 | trust strip (no id) | 4 short credibility badges |
| 6 | `#gallery` | 2 operating-room photos, new section not present in the reference site |
| 7 | `#locations` | Single `.location-card` (one clinic, unlike the reference site's two): address, phone, "call to confirm timings" placeholder, Call + Get Directions buttons, embedded Google Maps iframe |
| 8 | `#testimonials` | One real patient quote (Manjula T.) + WhatsApp feedback CTA for more (see "No fabricated content" below) |
| 9 | `#faq` | `<details>/<summary>` accordion; content must exactly mirror the FAQPage JSON-LD in `<head>` |
| 10 | site footer / `#contact` | Name, contact (mobile + landline, no email — not confirmed), clinic recap, socials |
| 11 | mobile sticky bar (no id) | Persistent Call/WhatsApp bar, mobile only |

An inlined SVG `<symbol>` sprite sits right after `<body>` (before the skip link).
All icons throughout the page reference it via `<svg class="icon"><use href="#icon-NAME"></use></svg>` — never inline a new one-off SVG; add a new `<symbol>` to the sprite instead so it stays reusable and stroke/fill styling stays consistent via `.icon` CSS. This project's sprite is a trimmed-down copy of the reference site's, plus one new `icon-eye` symbol for the ophthalmology-specific service cards.

## Design system (css/style.css)

Design tokens live under `:root` at the very top of the file, grouped by category
(Color, Type, Spacing, Radius/shadow, Layout). The stylesheet has a numbered section
map in its header comment (1. Design tokens … 17. Responsive tweaks) — when adding
new CSS, find the matching numbered section rather than appending to the bottom. Note
the numbering differs from the reference site's `drsagar/css/style.css` by +1 from
section 11 onward, because of the inserted "11. Gallery" section.

Key conventions:
- **8px spacing grid**: use `--space-1` through `--space-9`, never a raw px/rem value for spacing.
- **Color via tokens only**: `--brand-900/700/500/100` (blue), `--accent-600/700` (coral), `--whatsapp-green(-dark)`, `--color-bg/surface/text/text-muted/border`. Don't hardcode hex values in component rules. These token *names* match the reference site (so component CSS carried over unchanged), but the underlying hex *values* are this project's own palette — don't copy hex values from `drsagar/css/style.css` assuming the names mean the same colors.
- **`.container`** caps width at `--container-max` (1200px) with responsive inline padding — wrap new top-level section content in it.
- **`.card`** is the base surface for services/locations — reuse it (with a modifier class like `.service-card`) rather than writing a new box style.
- **`.gallery-grid`/`.gallery-item`** (new, section 11): fixed-aspect-ratio image tiles with `object-fit: cover` and a gradient caption overlay — see that section in `css/style.css` before adding more gallery photos.
- **Buttons**: `.btn` base + variant (`.btn-call`, `.btn-whatsapp`, `.btn-outline`) + optional size (`.btn-sm`, `.btn-block`). Every Call/WhatsApp button everywhere on the page uses these two variants consistently — don't introduce a third CTA color.
- Respects `prefers-reduced-motion`; `:focus-visible` has an explicit outline — preserve both when touching interactive elements.

## JavaScript (js/main.js)

Copied unmodified from the reference site — single IIFE, three responsibilities only:
mobile nav open/close, footer year auto-fill, and GA4 `contact_click` event tracking.
It is intentionally generic — any element anywhere on the page with
`data-analytics="contact_click"` automatically gets tracked, reading `data-method`
(`call`/`whatsapp`) and `data-loc` (which section, e.g. `header`, `hero`,
`location_lanja`, `footer`, `sticky_bar`) off the element.

**When adding a new Call/WhatsApp button, always add these three attributes** so it's
tracked automatically — no JS changes needed:
```html
data-analytics="contact_click" data-method="call|whatsapp" data-loc="<short_section_name>"
```

## Structured data (JSON-LD, in `<head>`)

One `@graph` with: a `Physician`, a single `MedicalClinic` (only one location, unlike
the reference site's two Kudal/Sawantwadi clinics), a `WebSite`, and a `FAQPage`. Two
hard rules:
1. The `FAQPage` `mainEntity` list must stay in sync with the visible `#faq` section — every `<details>` should have a matching `Question`/`acceptedAnswer` pair, verbatim.
2. Re-validate at https://search.google.com/test/rich-results after any edit to this block.

No `email` field and no `openingHoursSpecification` are present in the `Physician`/
`MedicalClinic` blocks — neither was confirmed at build time. Add them once real data
is available (see README.md's placeholder checklist).

## Analytics wiring

GA4 (`gtag.js`) and Search Console verification are both wired with placeholder IDs
(`G-XXXXXXXXXX`, `REPLACE_WITH_YOUR_SEARCH_CONSOLE_CODE`) — check `index.html` `<head>`
before assuming analytics are live. See README.md "Analytics setup" for the exact
activation steps; don't remove the placeholders, they're intentional until a human
completes setup.

## Duplication points — edit everywhere or not at all

No templating means these appear multiple times in `index.html` and must be
hand-edited in every location if they change:

- Mobile number (`+919604843929`) and WhatsApp deep link (`https://wa.me/919604843929?text=...`) — appear in header, mobile nav, hero, footer, mobile sticky bar, testimonials CTA, and the single location card.
- Landline (`02351-230500` / `230499`) — appears in the location card and footer only.
- Doctor name and credentials.
- Domain (`drnehapawaskar.com`, currently a placeholder — see README.md) — appears in `<head>` meta tags, the JSON-LD `@graph`, `robots.txt`, and `sitemap.xml`.

When asked to update a phone number, name, or domain, grep the whole file (and
`robots.txt`/`sitemap.xml`) for every occurrence rather than trusting a single edit.

## No fabricated content

This project has a strict rule (stated in README.md too): **placeholders must be
honest, not invented.** Do not write fake testimonials, guessed clinic hours, an
invented languages-spoken list, or made-up quotes. If a fact isn't confirmed, leave a
visible, findable placeholder (e.g. "Ask us — details coming soon", "Call to confirm
timings", or an HTML comment like `LINKEDIN_URL_HERE`) rather than filling the gap
with something plausible-sounding — even a low-risk regional guess (e.g. assuming
Marathi/Hindi/English) was deliberately left out for this reason.

## Images

No image pipeline — every image must be manually resized/compressed before adding
(see `process-images.ps1`, written against `System.Drawing` since this machine has no
Python/ImageMagick available — it can't encode `.webp`, so unlike the reference site
there is no `.webp` sibling for the hero image):
- Content photos: resize to real display width (hero ~800px, gallery ~1000px), keep under ~150KB.
- OG image: exactly 1200×630px, under ~300KB.
- Always set explicit `width`/`height` on `<img>`; add `loading="lazy"` below the fold.

## Related docs

- `README.md` — human-facing editing/deployment/analytics-activation instructions.
- `dr-neha-pawaskar-website-plan.md` — the original build plan this project followed (note: its assumption of a Kudal/Sindhudurg location was superseded by the real Lanja/Ratnagiri location found in `website_content.txt`).
- `website_content.txt` — the raw source content this site's copy was built from.
- `../drsagar/CLAUDE.md` — architectural reference for the sister site this project's structure and CSS component system were copied from.
