# CLAUDE.md - drnehapawaskar.com

Architectural reference for this project. Read this before making changes so edits
stay consistent with how the site is actually built - this is a hand-authored static
site with no build step, so consistency has to come from following the existing
patterns, not from tooling enforcing them.

## What this project is

A marketing/info site for Dr. Neha Pawaskar (consultant ophthalmologist &
cataract/phaco surgery specialist, consulting at four clinics in Sindhudurg district:
Om Kartavya Sadhana Hospital, Kudal; Gurukrupa Hospital, Kankavli; Redkar Hospital,
Malvan; and her own clinic in Banda): one main page plus small About, Contact and Terms
pages. Plain HTML/CSS/JS. No framework, no bundler, no package.json, no build step -
what's in this folder is exactly what gets deployed.

The live site is on **Hostinger** web hosting (LiteSpeed behind Hostinger's CDN,
`Server: hcdn`), deployed from this repo's `master` branch: a push goes live within
minutes. The only host-specific file is `.htaccess`. Don't add Cloudflare-style
`_headers` / `functions/` files - Hostinger ignores them.

Built as a sister site to `../drsagar/` (drsagarkolhe.com), reusing its architecture
and CSS component system with a new, deliberately distinct brand palette (cool blue +
warm coral, vs. the reference site's navy + teal) and one new section (`#gallery`)
that the reference site doesn't have.

## File map

```
index.html          the main page - almost all content lives here, in commented <section> blocks
about.html           bio, education, services list, where she consults (copy of #about + extras)
contact.html         phone/WhatsApp, urgent-care note, copies of all 4 location cards
terms.html           terms of use, medical disclaimer, privacy (LEGAL_REVIEW pending)
css/style.css        all styles; design tokens declared at the top under :root
js/main.js           mobile nav toggle, footer year, GA4 click tracking - copied unmodified from the reference build, fully generic
js/webmcp.js         WebMCP tools for in-browser AI agents (homepage only), see "Agent readiness"
img/                 processed/compressed images the site actually references (hero, 2 gallery photos, OG image, app icons)
assets/              original, unprocessed source photos - input only for process-images.ps1 (blocked by .htaccess)
favicon.svg / .ico, apple-touch-icon.png, site.webmanifest
robots.txt           includes the Content-Signal line (search=yes, ai-input=yes, ai-train=no)
sitemap.xml          clean URLs (/about, /contact, /terms), served by .htaccess rewrites
llms.txt             agent-facing site summary + links to key pages
index.md             Markdown copy of the homepage, served to agents (see "Agent readiness")
.htaccess            Hostinger server config: www->apex, clean URLs, Markdown negotiation,
                     Link header, .md content type, blocks repo-only files
process-images.ps1   one-off script that reads assets/ and generates everything in img/ - re-run/adapt if new source photos are added to assets/
README.md            editing/deployment instructions for a human maintainer
.claude/launch.json  local preview server (python http.server on 127.0.0.1:8125)
```

There is intentionally no templating engine, no includes, no CMS. Everything that
appears in more than one place (phone numbers, doctor name, clinic list) is duplicated
by hand across the `.html` files, `index.md` and `llms.txt` - see "Duplication points"
below before editing shared facts.

## Page structure (index.html)

Sections appear in this order, each wrapped in `<!-- ===== NAME ===== -->` /
`<!-- ===== END NAME ===== -->` comments (header/footer) or just a section-opening
comment (everything else). Find a section by searching its `id`:

| Order | `id` | Content |
|---|---|---|
| 1 | site header (no id, `class="site-header"`) | Brand name/credentials, primary nav, header Call/WhatsApp CTAs, mobile nav drawer |
| 2 | `#hero` (via `<main id="main">`) | Tagline, H1, credentials, bio, CTAs, credibility strip, portrait |
| 3 | `#about` | Long bio, education timeline, languages |
| 4 | `#services` | 8 service cards, each with its own `id` (e.g. `#service-cataract-phaco-surgery`) |
| 5 | trust strip (no id) | 4 short credibility badges |
| 6 | `#gallery` | 2 operating-room photos, new section not present in the reference site |
| 7 | `#locations` | Four `.location-card`s (Kudal, Kankavli, Malvan, Banda): address, phone, "Call to confirm timings" placeholder, Call + Get Directions buttons, embedded Google Maps iframe |
| 8 | `#testimonials` | One real patient quote (Manjula T.) + WhatsApp feedback CTA for more (see "No fabricated content" below) |
| 9 | `#faq` | `<details>/<summary>` accordion; content must exactly mirror the FAQPage JSON-LD in `<head>` |
| 10 | site footer / `#contact` | Name, contact (mobile, no email - not confirmed), clinic recap, socials; `.footer__links` row linking About / Contact / Terms |
| 11 | mobile sticky bar (no id) | Persistent Call/WhatsApp bar, mobile only |

### Inner pages (about.html, contact.html, terms.html)

They carry identical copies of the icon sprite, site header, site footer and sticky
bar, with header links rewritten to `/#services`, `/#gallery`, `/#locations`, `/#faq`,
"About" pointing to `/about`, and the brand linking to `/`. CSS and JS are referenced
root-relatively (`/css/style.css`, `/js/main.js`). Each page opens with a `.page-intro`
band; `terms.html` wraps its text in `<div class="container"><div class="prose">`.
Each has its own `<title>`, description, canonical, OG tags and a small JSON-LD node.
Their Call/WhatsApp buttons use `data-loc` values `about_page`, `contact_page` and
`contact_kudal` / `contact_kankavli` / `contact_malvan` / `contact_banda`.

Links to inner pages always use the clean form (`/about`, `/contact`, `/terms`), never
`.html`: `.htaccess` serves `about.html` at `/about` and 301-redirects `/about.html`
there. A header/footer change on `index.html` has to be copied into all three.

An inlined SVG `<symbol>` sprite sits right after `<body>` (before the skip link).
All icons throughout the page reference it via `<svg class="icon"><use href="#icon-NAME"></use></svg>` - never inline a new one-off SVG; add a new `<symbol>` to the sprite instead (in every `.html` file) so it stays reusable and stroke/fill styling stays consistent via `.icon` CSS. This project's sprite is a trimmed-down copy of the reference site's, plus one new `icon-eye` symbol for the ophthalmology-specific service cards.

## Design system (css/style.css)

Design tokens live under `:root` at the very top of the file, grouped by category
(Color, Type, Spacing, Radius/shadow, Layout). The stylesheet has a numbered section
map in its header comment (1. Design tokens … 17. Responsive tweaks) - when adding
new CSS, find the matching numbered section rather than appending to the bottom. Note
the numbering differs from the reference site's `drsagar/css/style.css` by +1 from
section 11 onward, because of the inserted "11. Gallery" section.

Key conventions:
- **8px spacing grid**: use `--space-1` through `--space-9`, never a raw px/rem value for spacing.
- **Color via tokens only**: `--brand-900/700/500/100` (blue), `--accent-600/700` (coral), `--whatsapp-green(-dark)`, `--color-bg/surface/text/text-muted/border`. Don't hardcode hex values in component rules. These token *names* match the reference site (so component CSS carried over unchanged), but the underlying hex *values* are this project's own palette - don't copy hex values from `drsagar/css/style.css` assuming the names mean the same colors.
- **`.container`** caps width at `--container-max` (1200px) with responsive inline padding - wrap new top-level section content in it.
- **`.card`** is the base surface for services/locations - reuse it (with a modifier class like `.service-card`) rather than writing a new box style.
- **`.gallery-grid`/`.gallery-item`** (section 11): fixed-aspect-ratio image tiles with `object-fit: cover` and a gradient caption overlay - see that section in `css/style.css` before adding more gallery photos.
- **Inner-page helpers** (section 3, Layout helpers): `.page-intro`, `.page-intro__lede`, `.prose` (+ `h2`, `.prose__meta`), `.cta-row`. `.footer__links` lives in section 15.
- **Buttons**: `.btn` base + variant (`.btn-call`, `.btn-whatsapp`, `.btn-outline`) + optional size (`.btn-sm`, `.btn-block`). Every Call/WhatsApp button everywhere on the site uses these two variants consistently - don't introduce a third CTA color.
- Respects `prefers-reduced-motion`; `:focus-visible` has an explicit outline - preserve both when touching interactive elements.

## JavaScript (js/main.js)

Copied unmodified from the reference site - single IIFE, three responsibilities only:
mobile nav open/close, footer year auto-fill, and GA4 `contact_click` event tracking.
It is intentionally generic - any element anywhere on the page with
`data-analytics="contact_click"` automatically gets tracked, reading `data-method`
(`call`/`whatsapp`) and `data-loc` (which section, e.g. `header`, `hero`,
`location_kudal`, `footer`, `sticky_bar`) off the element.

**When adding a new Call/WhatsApp button, always add these three attributes** so it's
tracked automatically - no JS changes needed:
```html
data-analytics="contact_click" data-method="call|whatsapp" data-loc="<short_section_name>"
```

## Structured data (JSON-LD, in `<head>`)

`index.html` has one `@graph` with: a `Physician` node typed
`["Physician", "LocalBusiness"]` (agent-readiness scanners only accept a node typed
exactly `Organization` or `LocalBusiness`) carrying `description`, `logo`, `sameAs`,
`telephone`, `address` (Kudal, her primary clinic), `areaServed`, `contactPoint`,
`knowsLanguage`, `hasCredential`, `availableService` (one per service card, with its
`#service-…` URL) and the nested patient `review`; four `MedicalClinic` nodes (Kudal,
Kankavli, Malvan, Banda) cross-linked to it via `"physician": {"@id": "…/#physician"}`;
a `WebSite` (`@id` `…/#website`, `publisher` → `#physician`); and a `FAQPage`.
Inner pages carry a small `AboutPage` / `ContactPage` / `WebPage` node pointing back at
`#physician` and `#website`. Hard rules:
1. The `FAQPage` `mainEntity` list must stay in sync with the visible `#faq` section - every `<details>` should have a matching `Question`/`acceptedAnswer` pair, verbatim.
2. Re-validate at https://search.google.com/test/rich-results after any edit to this block.
3. `sameAs` holds only verified profiles - currently her Google Business Profile as `https://www.google.com/maps?cid=6628311519856736568` (checked: same name, Kudal address, phone and website). Never add a guessed URL.
4. `js/webmcp.js` reads this block at runtime (the first `Physician` node's `telephone`, `email`, `jobTitle`, `description`, `hasCredential`, `availableService`, `knowsLanguage`; every `MedicalClinic`'s `name`, `address`, `telephone`, `openingHoursSpecification`; the `FAQPage`), so keep those `@type` and property names.

No `email` field and no `openingHoursSpecification` are present - neither was
confirmed. (Her Google Business Profile lists 9 AM-5 PM every day, but that was not
confirmed for the site, which says "Call to confirm timings".) Add them once real data
is available (see README.md's placeholder checklist); `webmcp.js` picks them up.

## Agent readiness

Set up to pass Hostinger's agent readiness scan (baseline 65/100 before these changes).
- **Trust anchors**: `about.html`, `contact.html`, `terms.html`, linked from every footer.
- **`llms.txt`** + **`index.md`**: summary and full Markdown copy of the homepage. `index.html` `<head>` advertises both with `<link rel="alternate" type="text/markdown">` / `<link rel="describedby">`.
- **Markdown negotiation**: `.htaccess` rewrites `/` to `index.md` when the `Accept` header lists `text/markdown` first (or asks for Markdown but not HTML), and adds a `Link` header plus `Vary: Accept` on the homepage. The `Link` value is in **single quotes** - Hostinger's LiteSpeed sends `\"` through literally. A syntax error in `.htaccess` returns HTTP 500 for the whole site, so check the live site after every edit to it.
- **Content-Signal** in `robots.txt`: `search=yes, ai-input=yes, ai-train=no` (owner's choice; `terms.html` "Use of content" says the same).
- **WebMCP** (`js/webmcp.js`, loaded only by `index.html`, after `main.js`): registers five read-only tools via `navigator.modelContext.registerTool()` - `get_doctor_profile`, `get_clinic_locations`, `get_contact_options`, `get_faq`, `create_whatsapp_booking_link` (builds a link; sends nothing). All data comes from the JSON-LD, so there is nothing to update here when facts change; with no hours in the JSON-LD it answers "Call to confirm timings". No-ops in browsers without WebMCP. The scan's `webmcp_tools` check still fails because Hostinger's CDN bot challenge serves headless browsers a 403 "Checking your browser" page; turning that off is the owner's call.
- **MCP Server Card** (`/.well-known/mcp/server-card.json`): intentionally not published - there is no MCP server, and a card must point at a real endpoint.

## Analytics wiring

GA4 (`gtag.js`) is live with Measurement ID `G-15GHFZD23F` (Dr. Neha's own property -
not drsagar's `G-115DKGYJL8`; don't mix them). The GA snippet is copied into every
`.html` file, so a new page needs it too. Search Console: `https://drnehapawaskar.com/`
is a verified URL-prefix property (verified via Google Analytics, with the
`google-site-verification` meta tag in `index.html` as a backup method; sitemap
submitted). Removing both the GA snippet and that meta tag would lose verification.

## Duplication points - edit everywhere or not at all

No templating means these appear multiple times across `index.html`, `about.html`,
`contact.html`, `terms.html`, `index.md` and `llms.txt`, and must be hand-edited in
every location if they change:

- Mobile number (`+917387013245`) and WhatsApp deep link (`https://wa.me/917387013245?text=...`) - header, mobile nav, hero, footer, mobile sticky bar, testimonials CTA and the Banda location card on every page, plus the About/Contact CTAs, `terms.html` "Contact", `index.md`, `llms.txt` and the JSON-LD (`telephone`, `contactPoint`).
- Clinic names and phones (Kudal `02362-222105`, Kankavli `02367-232909`, Malvan `9146885522`, Banda `7387013245`) - `#locations`, the footer "Clinics" column, the JSON-LD `MedicalClinic` nodes, `contact.html`'s location cards, `about.html`'s "Where she consults", the hero/about/FAQ text, `index.md` and `llms.txt`.
- Doctor name and credentials (also in the JSON-LD `hasCredential`).
- Homepage text (bio, services, FAQ, testimonial) - mirrored in `index.md`; the bio is also in `about.html`; services also in the JSON-LD `availableService`.
- Header/footer/sprite/sticky-bar markup - copied into all four `.html` files.
- Domain (`drnehapawaskar.com`) - `<head>` meta tags and JSON-LD of every page, `index.md`, `llms.txt`, `robots.txt`, `sitemap.xml`, `.htaccess`.

When asked to update a phone number, name, clinic or domain, grep the whole project for
every occurrence rather than trusting a single edit (`js/webmcp.js` needs no edit: it
reads the JSON-LD).

## No fabricated content

This project has a strict rule (stated in README.md too): **placeholders must be
honest, not invented.** Do not write fake testimonials, guessed clinic hours, made-up
quotes, guessed profile URLs or invented legal terms. If a fact isn't confirmed, leave
a visible, findable placeholder (e.g. "Call to confirm timings", or an HTML comment
like `LINKEDIN_URL_HERE` / `LEGAL_REVIEW`) rather than filling the gap with something
plausible-sounding.

## Images

No image pipeline - every image must be manually resized/compressed before adding
(see `process-images.ps1`, written against `System.Drawing` since this machine had no
ImageMagick available - it can't encode `.webp`, so unlike the reference site there is
no `.webp` sibling for the hero image):
- Content photos: resize to real display width (hero ~800px, gallery ~1000px), keep under ~150KB.
- OG image: exactly 1200×630px, under ~300KB. Bump the `?v=` on `og:image`/`twitter:image` (every `.html` file) when it changes.
- Always set explicit `width`/`height` on `<img>`; add `loading="lazy"` below the fold.

## Related docs

- `README.md` - human-facing editing/deployment/analytics-activation instructions.
- `drneha-agent-readiness-changes.md` - the brief the agent-readiness changes followed.
- `dr-neha-pawaskar-website-plan.md` - the original build plan (git-ignored; its location assumptions are out of date).
- `website_content.txt` - the raw source content this site's copy was first built from (git-ignored).
- `../drsagar/CLAUDE.md` - architectural reference for the sister site this project's structure and CSS component system were copied from.
