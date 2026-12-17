#!/usr/bin/env bash
# Publish public/ to Cloudflare Pages from a clean detached worktree of origin/main.
# Needs MYGGV_PAGES_CLOUDFLARE_API_TOKEN (Cloudflare Pages:Edit on account
# 18c8ae8a5d2ecced60a363bba044c702) in ~/.config/omp-secrets.env.
# Usage: scripts/deploy.sh
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
secrets="${XDG_CONFIG_HOME:-$HOME/.config}/omp-secrets.env"
[ -r "$secrets" ] || { echo "Missing $secrets" >&2; exit 1; }
# shellcheck disable=SC1090
. "$secrets"
: "${MYGGV_PAGES_CLOUDFLARE_API_TOKEN:?MYGGV_PAGES_CLOUDFLARE_API_TOKEN missing from $secrets (Cloudflare Pages:Edit token on account 18c8ae8a5d2ecced60a363bba044c702)}"
export CLOUDFLARE_API_TOKEN="$MYGGV_PAGES_CLOUDFLARE_API_TOKEN"
export CLOUDFLARE_ACCOUNT_ID=18c8ae8a5d2ecced60a363bba044c702

cd "$repo"
git fetch origin
worktree="$(mktemp -d)"
cleanup() {
  git -C "$repo" worktree remove --force "$worktree" 2>/dev/null || rm -rf "$worktree"
}
trap cleanup EXIT
git worktree add --detach "$worktree" origin/main
cd "$worktree"

vpx wrangler@4.166.0 pages deploy public --project-name=myggv --branch=main --commit-dirty=true
