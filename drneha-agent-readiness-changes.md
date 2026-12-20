# Agent-readiness changes to replicate on drnehapawaskar.com

**For:** the Claude session (or developer) working in the `drneha` project folder.
**Source:** the same changes were made and verified on the sister site drsagarkolhe.com
(local folder `../drsagar`, repo `Tejas411/drsagar`, commits `4d015b3` → `7ae6a62`).
That site went from failing these checks to **90/100 (A)** on Hostinger's agent
readiness scan. Use its files as working references; adapt every fact to Dr. Neha.

---

## Ground rules (read first)

1. **Follow this project's own CLAUDE.md.** Same architecture as drsagar: hand-written
   HTML/CSS/JS, no build step, design tokens, icon sprite, `data-analytics` CTA attributes.
2. **No fabricated content.** Never invent profile URLs, addresses, hours, legal terms or
   reviews. If a fact isn't in the repo or confirmed by the owner, leave a findable
   placeholder and ask.
3. **Ask the owner before starting** (one round of questions):
   - Content-Signal policy (recommended: `search=yes, ai-input=yes, ai-train=no`).
   - Verified profile URLs for `sameAs` (or permission to look up her Google Business Profile).
   - Confirm the live domain is `drnehapawaskar.com` (README still calls it a placeholder,
     but it is live on Hostinger: `Server: hcdn`).
4. **Hosting is Hostinger (LiteSpeed + Hostinger CDN).** Server behaviour goes in
   `.htaccess`. Do **not** add Cloudflare `_headers` / `functions/` (tried on drsagar first;
   Hostinger ignores them).
5. **Run a baseline scan first** with the Hostinger connector
   (`agent-readiness_scans_run` → poll `agent-readiness_scans_get` for `drnehapawaskar.com`),
   so you fix what actually fails and can compare afterwards.

---

## Changes

### 1. About, Contact and Terms pages (check: `trust_anchors`)

- Create `about.html`, `contact.html`, `terms.html` at the root. Build them from
  `index.html`'s own blocks (CLAUDE.md "future multi-page split" recipe): copy the
  `<head>` favicons + GA4 snippet, the icon sprite, the `SITE HEADER` block, the
  `SITE FOOTER` block and the mobile sticky bar into each.
- In the copied header: brand links to `/`; section links become `/#services`,
  `/#gallery`, `/#locations`, `/#faq`; "About" links to `/about`.
- Each page: `<title>`, meta description, canonical `https://drnehapawaskar.com/<slug>`,
  OG tags, and a small JSON-LD node (`AboutPage` / `ContactPage` / `WebPage`) with
  `"about": {"@id": "https://drnehapawaskar.com/#physician"}` (use whatever `@id` her
  Physician node actually has) and `"isPartOf": {"@id": "…/#website"}`.
- **about.html**: page-intro band + the existing `#about` content + list of services
  linking to `/#service-…` anchors + "where she consults" + Call/WhatsApp CTAs
  (`data-loc="about_page"`).
- **contact.html**: Call/WhatsApp CTAs (`data-loc="contact_page"`), direct phone/email card,
  urgent-care note (reuse the FAQ's wording), and copies of all 4 location cards
  (retag `data-loc` to `contact_<town>`).
- **terms.html**: terms of use, medical disclaimer (general info, not medical advice; no
  doctor–patient relationship; emergencies → nearest hospital or call 112), clinic timings
  may change, privacy (no forms/accounts; data shared by phone/WhatsApp/email used to
  respond; Google Analytics cookies; embedded Google Maps cookies), use of content (matches
  the Content-Signal), external links, changes, contact. Add an HTML comment
  `LEGAL_REVIEW: drafted from what the site does, not reviewed by a lawyer`, plus a
  "Last updated" date. Describe only what this site really does.
- Reference: `../drsagar/about.html`, `contact.html`, `terms.html`.

**Footer links on every page** (inside `.footer__bottom`):

```html
<nav class="footer__links" aria-label="Site information">
  <a href="/about">About</a>
  <a href="/contact">Contact</a>
  <a href="/terms">Terms &amp; Privacy</a>
</nav>
```

**CSS** (add to the matching numbered sections of `css/style.css`, tokens only):
`.page-intro`, `.page-intro__lede`, `.prose` (+ `h2`, `__meta`), `.cta-row` in Layout
helpers; `.footer__links` in the footer section; a mobile `.page-intro` padding tweak in
the ≤767px block. Copy from `../drsagar/css/style.css` (search `page-intro`, `footer__links`).
Wrap terms text as `<div class="container"><div class="prose">…</div></div>` so it lines up
with the heading.

**Links use clean URLs** (`/about`, not `/about.html`). `.htaccess` (step 6) serves them.

### 2. `llms.txt` (checks: `llms_txt_exists`, `llms_txt_quality`)

Root file: `# Dr. Neha Pawaskar - <title>`, a `>` summary (qualifications, specialty, the
4 clinics and days, how to book, no referral if true), one line of conditions treated and
languages, then `## Pages` with absolute links: homepage Markdown (`/index.md`), `/about`,
`/contact`, `/terms`; `## Optional`: homepage HTML and sitemap. Reference: `../drsagar/llms.txt`.

### 3. `index.md`: Markdown copy of the homepage (check: `markdown_negotiation`)

Full homepage content in Markdown: name + credentials, booking (phone, WhatsApp link,
email), languages, about + education, services, each clinic (address, phone, hours,
directions link), testimonials (verbatim), the full FAQ (verbatim), disclaimer link.
Reference: `../drsagar/index.md`. Add to `<head>` of `index.html`:

```html
<link rel="alternate" type="text/markdown" href="/index.md" title="Markdown version">
<link rel="describedby" type="text/plain" href="/llms.txt" title="llms.txt">
```

### 4. `robots.txt` Content-Signal (check: `content_signals`)

```
# Content Signals (https://contentsignals.org): how this site's content may be used.
User-agent: *
Content-Signal: search=yes, ai-input=yes, ai-train=no
Allow: /

Sitemap: https://drnehapawaskar.com/sitemap.xml
```

(Use the owner's chosen values.)

### 5. `sitemap.xml`

Add `/about`, `/contact`, `/terms` (clean URLs) and bump every `<lastmod>` to today.

### 6. `.htaccess` for Hostinger (checks: `markdown_negotiation`, `link_headers`, plus clean URLs, www, privacy)

Copy `../drsagar/.htaccess` and replace `drsagarkolhe\.com` / `drsagarkolhe.com` with
`drnehapawaskar\.com` / `drnehapawaskar.com`. It does five things:

1. `www.` → apex 301 (HTTP→HTTPS is already done by Hostinger: don't add it, it can loop behind the CDN).
2. 403 for repo-only files: `CLAUDE.md`, `README.md`, `.claude/`, `.git*`. **Also add this
   project's own non-site files**: `website_content.txt`, `dr-neha-pawaskar-website-plan.md`,
   `process-images.ps1`, `assets/` (originals; README says they aren't meant to be served).
3. Homepage + `Accept: text/markdown` (listed first, or without `text/html`) → `/index.md`.
4. Clean URLs: `/about` serves `about.html`; `/about.html` and `/index.html` 301 to the clean form.
5. On `index.html`/`index.md`: `Link` header + `Vary: Accept`; `AddType text/markdown .md`.

**Gotcha (cost a redeploy on drsagar):** wrap the `Link` value in **single quotes**.
Hostinger's LiteSpeed sends `\"` through literally, producing a malformed header:

```apache
Header set Link '</index.md>; rel="alternate"; type="text/markdown", </llms.txt>; rel="describedby"; type="text/plain"'
```

A syntax error in `.htaccess` makes the whole site return 500. There's no local Apache, so
push and check the live site straight away; revert if broken.

### 7. JSON-LD (checks: `organization_completeness`, `same_as`, `schema_breadth`)

Her graph currently has `Person`, `Physician`, 4× `MedicalClinic`, `WebSite`, `FAQPage`, `Review`.

- **Business node**: the scanner only accepts a node typed *exactly* `Organization` or
  `LocalBusiness` (subtypes like `Physician` don't count). Change the Physician node to
  `"@type": ["Physician", "LocalBusiness"]` and make sure it has `name`, `url`, `telephone`,
  `address` (her primary clinic's real address), plus `description`, `logo`
  (`/img/icon-512.png`), `areaServed`, `contactPoint` (appointments, phone, email,
  `availableLanguage`), `hasCredential` (her degrees as `EducationalOccupationalCredential`),
  `availableService` (one `MedicalProcedure`/`MedicalTherapy` per service card, with the
  `#service-…` URL). Check how the existing `Person` node relates and keep the `@id`
  cross-links consistent rather than duplicating facts.
- **`sameAs`** on that node: verified profiles only. Her Google Business Profile is the
  quickest win: find the listing on Google Maps, confirm name/address/phone/website match,
  then use the stable form `https://www.google.com/maps?cid=<decimal>`. The decimal is the
  second hex number in the place URL's `!1s0x…:0x…` part, converted to decimal
  (e.g. `node -e "console.log(BigInt('0x…').toString())"`). Open the cid URL to confirm it
  lands on the same listing. Also compare the listing's hours with the site's.
- **`WebSite`**: add `"@id": "…/#website"`, `"inLanguage": "en"`,
  `"publisher": {"@id": "…/#physician"}`.
- FAQPage must still mirror the visible FAQ verbatim (CLAUDE.md rule). Validate all blocks
  parse, then run Google's Rich Results test.

### 8. WebMCP tools (check: `webmcp_tools`)

Copy `../drsagar/js/webmcp.js` to `js/webmcp.js` and load it on the homepage only, after `main.js`:

```html
<!-- WebMCP tools for in-browser AI agents; reads the JSON-LD above, no-ops elsewhere. -->
<script src="js/webmcp.js"></script>
```

It registers 5 read-only tools via `navigator.modelContext.registerTool()`
(`get_doctor_profile`, `get_clinic_locations`, `get_contact_options`, `get_faq`,
`create_whatsapp_booking_link`) and builds every answer from the JSON-LD, so no facts
are duplicated. **Adapt:**
- The 5 tool `description` strings and the WhatsApp message say "Dr. Sagar Kolhe" /
  "Hi Dr. Kolhe": change to Dr. Neha Pawaskar.
- It reads the **first node typed `Physician`** (`telephone`, `email`, `jobTitle`,
  `hasCredential`, `availableService`, `knowsLanguage`), all `MedicalClinic` nodes
  (`name`, `address.addressLocality`, `telephone`, `openingHoursSpecification`) and
  `FAQPage`. If her phone, email or languages live on the `Person` node, either move them
  to the Physician node or adjust the script.
- Test in a browser console by mocking `navigator.modelContext` and loading the script
  (see "Verify" below).

Don't expect this check to pass on the scan: see "Known limitation".

### 9. Em dashes

drsagar replaced `—` and `&mdash;` with `-` across site content. drneha's commit `41e8bac`
already did an "em dash cleanup", so just keep new pages/files dash-free.

### 10. Docs

Update `CLAUDE.md` (file map; inner-page structure; Hostinger + `.htaccess`; agent-readiness
section; JSON-LD rules incl. sameAs and webmcp.js reading it; duplication points now span
all `.html` files + `index.md` + `llms.txt`; GA snippet in every page) and `README.md`
(file list, placeholders incl. `LEGAL_REVIEW`, GA ID in every `.html`, Hostinger deployment
+ curl checks, local preview note: clean links need `npx serve`, or open `/about.html`
locally). Reference: `../drsagar/CLAUDE.md`, `../drsagar/README.md`.

---

## Skipped on purpose

- **MCP Server Card** (`/.well-known/mcp/server-card.json`, 4 pts): only publish it for a
  real MCP server. The site has none, so don't create one.

## Known limitation: Hostinger CDN bot challenge

On drsagar the `webmcp_tools` check (6 pts) still fails with "the rendered homepage
returned an error". The code is fine (verified: all 5 tools register in headless Chrome with
`--enable-features=WebMCPTesting`). The cause is the **Hostinger CDN's bot protection**:
browser-like clients first get a "Checking your browser… Just a moment" page with HTTP 403,
and the scanner's headless Chromium treats that as an error. The owner chose to keep the
CDN on and accept the lost points. drneha is behind the same CDN (`Server: hcdn`), so expect
the same result. Turning off the CDN, or loosening its bot protection in hPanel if offered,
is the owner's call. Don't change it unasked.

---

## Verify after pushing (Hostinger deploys `main` within ~1 min)

PowerShell: use `curl.exe`, not `curl`.

```
curl.exe -sI https://drnehapawaskar.com/                                   # 200, Link: header with plain quotes
curl.exe -s -H "Accept: text/markdown" https://drnehapawaskar.com/ -o NUL -w "%{content_type}"   # text/markdown
curl.exe -s -H "Accept: text/html, text/markdown;q=0.5" https://drnehapawaskar.com/ -o NUL -w "%{content_type}"  # text/html
curl.exe -s -o NUL -w "%{http_code}" https://drnehapawaskar.com/about      # 200 (also /contact, /terms)
curl.exe -s -o NUL -w "%{http_code} %{redirect_url}" https://drnehapawaskar.com/about.html   # 301 -> /about
curl.exe -s -o NUL -w "%{http_code} %{redirect_url}" https://www.drnehapawaskar.com/         # 301 -> apex
curl.exe -s -o NUL -w "%{http_code}" https://drnehapawaskar.com/CLAUDE.md  # 403
curl.exe -s https://drnehapawaskar.com/robots.txt                          # Content-Signal line
```

WebMCP console test (homepage, local or live):

```js
const t = {}; Object.defineProperty(navigator, "modelContext", { configurable: true, value: { registerTool: x => t[x.name] = x } });
await new Promise(r => { const s = document.createElement("script"); s.src = "/js/webmcp.js?" + Date.now(); s.onload = r; document.body.append(s); });
console.log(Object.keys(t), JSON.parse((await t.get_clinic_locations.execute({})).content[0].text));
```

Then re-run the agent readiness scan and compare check by check with the baseline.
**Expected:** everything passes except `webmcp_tools` (CDN) and `mcp_server_card` (no server),
roughly 90/100 (A) once `sameAs` is in.
