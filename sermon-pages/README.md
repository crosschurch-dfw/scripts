# Sermon Pages

Squarespace Code Block HTML for the sermon library pages on both campuses.

| File | Campus | Squarespace page |
|------|--------|-----------------|
| `nrh-sermons.html` | NRH | nrh.ccdfw.org/sermons (or similar) |
| `nfw-sermons.html` | NFW | nfw.ccdfw.org/sermons (or similar) |

## Features

- **Recent Messages** tab — grid sorted by date, searchable, filterable by series
- **Browse by Book** tab — groups sermons by Bible book with message counts
- Custom book dropdown with OT/NT sections
- Responsive (3-col → 2-col → 1-col grid)
- 30-minute localStorage cache of Vimeo data
- Fetches from GitHub Pages JSON first (fast), falls back to Vimeo API

## Deploying to Squarespace

1. Open `nfw-sermons.html` (or `nrh-sermons.html`) in a text editor
2. Select all → Copy
3. In Squarespace: Edit page → Add Block → Code
4. Paste the entire contents, set type to HTML
5. Save and publish

## Updating the Vimeo Token or Showcase ID

Open the file and find the CONFIG block near the top:

```javascript
const TOKEN       = 'your-vimeo-token-here';
const SHOWCASE_ID = '7211355';   // NFW showcase ID
```

- `TOKEN` — Vimeo API access token (same one used in GitHub Actions secrets)
- `SHOWCASE_ID` — the numeric ID from the Vimeo showcase URL

## JSON Data Source

The pages fetch sermon data from:
- NRH: `https://crosschurch-dfw.github.io/scripts/data/nrh-videos.json`
- NFW: `https://crosschurch-dfw.github.io/scripts/data/nfw-videos.json`

These are updated automatically every Sunday by the GitHub Action. If the JSON fetch fails, the page falls back to hitting the Vimeo API directly.
