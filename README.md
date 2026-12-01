# 04 · Ulam Galaxy

**Creatio week 1 · sketch queue item 04** — subject: number theory / astronomy.

**Pitch (one line):** The Ulam prime spiral — 180,625 integers wound into a square, every prime kept as a point of light — spun slowly into a galaxy with an amber core, a blue-violet rim, and a dust layer that turns at its own rate.

## Concept

Plot the integers 1…N² on a square spiral and mark the primes: mysterious diagonals appear, many of them traced to quadratic polynomials like `4n² + 2n + 41`. This piece treats that plot as astronomy rather than arithmetic — primes become stars, brightness and colour follow galactic radius (amber core → white mid-arm → blue-violet rim), and the axes and main diagonals glow a little warmer because that is where the structure lives.

Two baked layers rotate at different rates for a cheap differential-rotation parallax:

- **star layer** — one dot per prime (≈15k), size/alpha biased toward the core;
- **dust layer** — radial core glow + halo + 14,000 seeded motes (bluish/violet with a few warm).

On top: breathing zoom, a slow global flicker, optional motion trails (primes streak as they spin), vignette and film grain. Everything build-time random is seeded (`mulberry32`), so renders are deterministic.

**Controls:** wheel zooms · drag steers the spin (and vertical drag zooms) · `space` pauses · `d` dust · `t` trails · spin slider 0–2.5×. Honours `prefers-reduced-motion` (starts static, no trails).

## Stack

- Plain single-file Canvas 2D, **no build, no dependencies** — `dist/index.html` is the whole site.
- Sieve of Eratosthenes to 180,625 (Uint8Array), Ulam walk in O(N²) filling `Int16Array` coordinates.
- Two 2000×2000 offscreen layers baked once at load; each frame is two `drawImage`s under rotation/scale (`lighter` composite) plus overlays.
- Headless verification: `?headless=1` renders one deterministic frame (t = 20) and writes a JSON report into a hidden `<pre id="report">` — prime count, dust count, luminance probes (centre vs. mid-disc), lit-pixel fraction, caught errors. No rAF dependence (plain headless chromium never fires rAF).

## Run locally

```sh
cd dist && python3 -m http.server 8000
# → http://localhost:8000/          live
# → http://localhost:8000/?headless=1  deterministic self-report
```

## Deploy

`deploy.sh` (adapted from 03): sanity → ensure repo via REST (token grepped from `/workspace/.hermes/.env`, never printed) → push `main` (source + shots) → push `gh-pages` (dist, throwaway clone) → create Pages only if GET 404 (**POST-only, never PUT** — PUT flips `build_type`) → 90 s URL poll. Exit 0 LIVE / 2 PENDING.

## Links

- Live: https://daniclaw.github.io/creatio-04-ulam-galaxy/
- Repo: https://github.com/daniclaw/creatio-04-ulam-galaxy
