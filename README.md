# web-lab

A review space for Seán's websites. Draft versions are built here and checked in a browser **before** anything is pushed to a site's `main` branch (which publishes the live site).

**Lab address:** https://seanbarry-chem.github.io/web-lab/ — each site is in its own folder, e.g. `/web-lab/alp-text/`.

## Workflow
1. Make changes on a branch of the site's repo (e.g. `alp-text`, branch `draft`), never directly on `main`.
2. Stage the branch into the lab: `tools/stage.sh <name> <git-url> <branch>` (needs Quarto for Quarto sites), then commit and push this repo. The lab rebuilds in about a minute.
3. Review at the lab address. Every page has a yellow **LAB PREVIEW** bar showing the branch, commit, and build time.
4. When approved, merge the branch into the site's `main`. That publishes the live site.

## What the stage script changes in preview builds
- removes `CNAME`, `robots.txt`, and `sitemap.xml`, so the lab never claims the live domain
- strips analytics (GoatCounter), so reviews don't count as readers
- adds `noindex, nofollow` to every page, plus the preview bar

The lab is a public repo (GitHub Pages is free only for public repos). The address is hard to find and isn't indexed by search engines, but it isn't secret. Don't stage anything confidential.
