---
name: web-seo
description: Technical SEO rules for server-rendered sites, covering canonical URLs, robots meta, sitemaps, title and description limits, paginated listings, structured data and social cards. Use when writing or reviewing page metadata, a sitemap, an llms.txt, JSON-LD or a listing route with pages. Copy and keyword choice are out of scope.
license: MIT
---

# Web SEO

One predicate decides whether a document is indexable. The robots meta, the sitemap and `llms.txt` all call it, so they cannot disagree.

## Canonical and robots

- Every indexable page emits one `<link rel="canonical">` with an absolute URL: the editor's override when set, the computed URL otherwise.
- An indexable page emits no robots meta. `noindex` keeps `follow` unless the document also asks for `nofollow`.
- A draft preview is always `noindex, nofollow`, whatever the document's own flags.
- A page with nothing of its own to rank is `noindex` until it has content: an empty category, an author with no bio and no description.
- A legacy path answers with a 301 to the current one and is never advertised as canonical.

## Sitemap

- List published, indexable documents and the static routes, each at its canonical URL.
- Leave out drafts, `noindex` documents, documents whose canonical points elsewhere, redirects and listings with no items.
- A collection with no detail route contributes its listing URL only.

## Titles and descriptions

- A `<title>` stays within 60 characters. When the brand suffix would push it past, drop the suffix. Never truncate the title itself.
- A description stays within 160 characters. A hand-written fallback is at least 70.
- `og:title` on a detail page carries no brand suffix, because `og:site_name` already names the site.

## Paginated listings

- Each page is self-canonical, and page 1 collapses to the base listing URL.
- From page 2 on, the title and the description name the page number, so no two pages share metadata.
- Emit no `rel="next"` or `rel="prev"`.

## Structured data

- JSON-LD describes only what the page shows. Gate each type on the content: `FAQPage` needs a rendered FAQ, `VideoObject` a video, `Offer` a price.
- Site-wide graphs (`Organization`, `WebSite`) render once, from the layout.
- `BreadcrumbList` needs at least two steps.
- One `<script type="application/ld+json">` per graph is enough. Merging into one `@graph` is optional.

## Social cards

- Every indexable page sets `og:title`, `og:description`, `og:image`, `og:type` and `og:site_name`, plus the Twitter card equivalents.
- The card image is a dedicated crop at the card's aspect ratio, not the body image scaled.

## Languages

- A single-language site emits no `hreflang`. A multilingual one emits a full reciprocal set on every page, including a self reference.
