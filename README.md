# Cross Church DFW — Scripts & Tools

Automation scripts, sermon page code, and supporting tools for Cross Church NRH and NFW campuses.

## Repository Structure

```
crosschurch-dfw/
├── nrh/                    # North Richland Hills campus
│   ├── nvs33/              # NVS-33 encoder stream control
│   ├── kaleo/              # Kaleo translation start/stop
│   └── projectors/         # Projector power control
├── nfw/                    # North Fort Worth campus
│   ├── kaleo/              # Kaleo translation start/stop
│   └── restart/            # Computer restart dialogs (ProPresenter + Audio)
├── sermon-pages/           # Squarespace sermon library HTML (NRH + NFW)
├── data/                   # Sermon video JSON (served via GitHub Pages)
├── scripts/                # Node.js script that fetches Vimeo data
└── .github/workflows/      # GitHub Actions (auto-updates sermon JSON weekly)
```

## GitHub Pages — Sermon JSON

This repo serves sermon video data at:
- `https://crosschurch-dfw.github.io/scripts/data/nrh-videos.json`
- `https://crosschurch-dfw.github.io/scripts/data/nfw-videos.json`

The sermon pages fetch from these URLs first (fast CDN), then fall back to the Vimeo API if needed. The GitHub Action updates these files automatically every Sunday–Monday.

**To trigger a manual update:** Go to Actions → "Update Sermon Videos JSON" → Run workflow.

## Campuses

| Campus | Folder | Key Systems |
|--------|--------|-------------|
| North Richland Hills (NRH) | `nrh/` | NVS-33 encoder, Kaleo, 3× projectors |
| North Fort Worth (NFW) | `nfw/` | Kaleo, computer restart scripts |

## Secrets Required (GitHub Actions)

| Secret | Description |
|--------|-------------|
| `VIMEO_TOKEN` | Vimeo API access token for fetching sermon videos |

Add at: **Settings → Secrets and variables → Actions → New repository secret**

## Deploying Scripts to FOH Computers

See the README in each campus folder for the specific deploy commands and machine details.

## Maintainer Handoff

If you're new here — start with the README in the campus folder you're working on. Each folder explains what the scripts do, how to run them, and what to do when something breaks.
