#!/usr/bin/env bash
# Creatio 04 deploy: static site (no build step) → ensure repo → push main (source)
# → push gh-pages (dist) → create Pages ONCE if missing (POST only, never PUT) → poll URL.
# All git transport over SSH (host alias github.com-daniclaw); token read via grep, never printed.
set -euo pipefail

OWNER=daniclaw
REPO=creatio-04-ulam-galaxy
DESC="Creatio 04 - ulam galaxy: the Ulam prime spiral spun into a slowly rotating galaxy with parallax dust (plain Canvas 2D, no build)."
GITNAME=daniclaw
GITMAIL=daniclaw@users.noreply.github.com
MSG="${1:-Creatio 04 · ulam-galaxy — sketch: Ulam prime spiral as a slow rotating galaxy, parallax dust, amber core to violet rim}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

tok=$(grep -E '^GITHUB_DANICLAW_TOKEN=' /workspace/.hermes/.env | head -1 | cut -d= -f2- | tr -d '\r')
[ -n "$tok" ] || { echo "FATAL: no token" >&2; exit 1; }
api() { curl -s -H "Authorization: Bearer $tok" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28" "$@"; }

echo "== sanity"
grep -q '</html>' dist/index.html || { echo "FATAL: dist/index.html incomplete" >&2; exit 1; }

echo "== repo"
code=$(api -o /dev/null -w '%{http_code}' "https://api.github.com/repos/$OWNER/$REPO")
if [ "$code" = "404" ]; then
  code=$(api -o /dev/null -w '%{http_code}' -X POST https://api.github.com/user/repos \
    -d "{\"name\":\"$REPO\",\"description\":\"$DESC\",\"private\":false,\"has_issues\":false,\"has_projects\":false,\"has_wiki\":false,\"auto_init\":false}")
  [ "$code" = "201" ] || { echo "FATAL: repo create http $code" >&2; exit 1; }
  echo "created $OWNER/$REPO"; sleep 4
else
  echo "exists $OWNER/$REPO"
fi
api -o /dev/null -w 'topics:%{http_code}\n' -X PUT "https://api.github.com/repos/$OWNER/$REPO/topics" \
  -d '{"names":["creatio","generative-art","ulam-spiral","primes","number-theory","galaxy","canvas","creative-coding","math-art"]}'

echo "== main (source)"
git init -q 2>/dev/null || true
git remote get-url origin >/dev/null 2>&1 || git remote add origin "git@github.com-daniclaw:$OWNER/$REPO.git"
git checkout -q -B main
git add -A
if ! git diff --cached --quiet; then
  git -c user.name="$GITNAME" -c user.email="$GITMAIL" commit -q -m "$MSG"
fi
git push -q -u origin main
echo "pushed main $(git rev-parse --short HEAD)"

echo "== gh-pages (dist)"
P=/root/creatio/.pages/$REPO
rm -rf "$P"
git clone -q "git@github.com-daniclaw:$OWNER/$REPO.git" "$P"
cd "$P"
if git ls-remote --heads origin gh-pages | grep -q gh-pages; then
  git checkout -q -B gh-pages origin/gh-pages
else
  git checkout -q --orphan gh-pages
fi
find . -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R "$ROOT/dist/." .
touch .nojekyll
git add -A
git -c user.name="$GITNAME" -c user.email="$GITMAIL" commit -q -m "deploy $(date -u +%FT%TZ)"
git push -q -u origin gh-pages
echo "pushed gh-pages $(git rev-parse --short HEAD)"

echo "== pages (create once if missing; POST only — NEVER PUT, PUT flips build_type)"
pcode=$(api -o /dev/null -w '%{http_code}' "https://api.github.com/repos/$OWNER/$REPO/pages")
if [ "$pcode" = "404" ]; then
  ccode=$(api -o /dev/null -w '%{http_code}' -X POST "https://api.github.com/repos/$OWNER/$REPO/pages" \
    -d '{"source":{"branch":"gh-pages","path":"/"}}')
  echo "pages create POST -> $ccode (409 = auto-create beat us, fine)"
else
  echo "pages exists (http $pcode) — not touching it"
fi

echo "== poll"
URL="https://$OWNER.github.io/$REPO/"
for i in $(seq 1 9); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$URL?v=$i")
  echo "  $URL -> $code"
  [ "$code" = "200" ] && { echo "LIVE $URL"; exit 0; }
  sleep 10
done
echo "PENDING $URL (not 200 after 90 s)"
exit 2
