# AGENTS.md: myggv-website-repo

Static showcase site of MyGGV, hosted on `myggv.com`. Hard requirements are in `.omp/RULES.md`.
Read `~/.omp/agent/bank/myggv-website-repo.md` for project identity and structural decisions.

## Commands

- Preview with the `_headers` rules applied, as Pages serves it: `vpx wrangler@4.166.0 pages dev public`.
- No `package.json`, so no script and no `scripts.gate`: Archon's `story` workflow cannot run here (its `prealable` node requires `scripts.gate`).

## Deployment

- `scripts/deploy.sh` publishes `public/` to Cloudflare Pages from a detached worktree of `origin/main`
  (`vpx wrangler@4.166.0 pages deploy public --project-name=myggv --branch=main --commit-dirty=true`,
  account `18c8ae8a5d2ecced60a363bba044c702`). Needs `MYGGV_PAGES_CLOUDFLARE_API_TOKEN` (Pages:Edit)
  in `~/.config/omp-secrets.env`; nothing deploys on push.
- The custom domains `myggv.com`, `www.myggv.com` and `links.myggv.com` are attached to the Pages
  project `myggv` in the Cloudflare dashboard. GitHub Pages is disabled on this repository.

## Site specifics

- `public/gps-privacy-policy.html` and `gps-support.html` serve the separate MyGGV GPS app
  (`com.myggv.gps`, repo `new-ggv-gps`) as its privacy and support URLs.
- `public/i/index.html` is the referral landing (`?ref=CODE`): it redirects to the store detected
  from the user agent and passes the code through the `referrer` parameter (Android).
- `public/vendor/motion.js` is the self-hosted UMD build of the `motion` npm package (global
  `Motion`, licence in `public/vendor/motion.LICENSE.md`). To update it, copy
  `dist/motion.js` from the package tarball.
- Every page's `<head>` adds the `motion` class to `<html>` unless `prefers-reduced-motion: reduce`.
  While it is set, `[data-reveal]` elements are hidden until `animations.js` animates them;
  `animations.js` removes the class if Motion failed to load.
- `public/leaves.js` inserts its own `<canvas>` behind the content of every page.
- The two `.well-known` rules in `_headers` force `Content-Type: application/json`: without it iOS
  opens Safari instead of the app.
- Changing the app's signing certificate on the app side silently breaks Universal/App Links, with
  no build error to flag it.
