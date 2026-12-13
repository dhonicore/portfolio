# Dhoni — portfolio

A monochrome portfolio built as one static HTML file with local fonts and a raw-WebGL potential-flow background.

## Run

```bash
cd /home/dhon1/portfolio
python3 -m http.server 8001
# open http://localhost:8001
```

There is no build step, framework, external font request, or runtime dependency. Routes are `/`, `/blog/`, and `/projects/`; legacy root hash links also work. The subpage entry points are symlinks to the single shared `index.html`.

## Structure

```text
.
├── index.html              # site, styles, routing, shader, and interactions
├── config.js               # contact email (PORTFOLIO_CONFIG.EMAIL)
├── robots.txt              # crawler rules and sitemap pointer
├── sitemap.xml             # home, projects, and writing URLs
├── fonts/
│   ├── display.woff2       # Syne 800 — name and section titles only
│   ├── ui.woff2            # Familjen Grotesk 400
│   └── ui-medium.woff2     # Familjen Grotesk 500
├── fonts.sh                # role-based OTF/TTF → WOFF2 converter
├── blog/index.html         # symlink to ../index.html
├── projects/index.html     # symlink to ../index.html
├── originals/              # historical prototypes
├── screenshots/            # final captures and frame-time report
└── art-lab.html            # separate rendering experiments
```

## Design

- The home viewport contains lowercase 15px navigation and text social links, the large `Dhoni` wordmark, a two-line bio, and a scroll cue into the selected work.
- Each name letter has its own span. JavaScript measures the natural word width and sets an uncapped font size so it spans margin to margin. The hidden `o` reserves its glyph space and supplies the sphere anchor; the shader renders the shaded, ordered-dither sphere in its place.
- The display face is restricted to the name and section titles. UI copy is lowercase and uses the local UI face. Both fonts use `font-display: swap`; the display font is preloaded.
- Projects and writing remain available below the home viewport and through the subpage routes. Both lists show NoBunk and ArthaCheck with live-site and source links, sphere markers, and a hover/focus tooltip. There are no hero contrast panels, staggered reveals, role/status lines, or CTA.

## Fallbacks and accessibility

- Without JavaScript, all sections render stacked, the wordmark scales down on narrow screens, and the static email link stays visible. The copy button stays hidden because it needs JavaScript.
- If WebGL is unavailable, the page switches to the static gradient, fits the wordmark to the hero, shows the sphere period, and provides the same project tooltips on hover and keyboard focus. A lost context hides the canvas, swaps to the static treatment, and rebuilds the shader when the context is restored.
- Copy failures are reported visibly and through a polite live region, with a select-and-copy hint. The skip link sits above the fixed header, route changes update the title and social metadata and focus the new heading, and reduced-motion users get immediate route swaps without fades or flow animation.

## Flow renderer

The original closed-form physics is retained: a uniform stream plus a stationary doublet for the sphere and a second eased doublet for the pointer. Streamlines are iso-contours of the stream function, while velocity potential drives moving brightness pulses.

Rendering and interaction details:

- Streamlines are iso-contours of the stream function: contour distance is measured in physical pixels via `fwidth` (1px core, soft 1px edge), then rendered through the 4x4 Bayer ordered dither on the physical pixel grid — fine dots and dashes, dense near the sphere, sparse in the far field. Soft brightness pulses travel along the lines; there are no hard dash gaps. Far dim pixels early-out before the line math; wake/falloff exps are evaluated once per pixel.
- Sphere shading is 25% brighter with a crisp 1px edge and a thin dim rim ring just outside it, nearby flow reaches full brightness over 2.5 sphere radii, and the far-field ambient floor is 0.25 on home and 0.06 on subpages. The final composite (lines, sphere, glow) is dithered once on the physical grid.
- Flow motion uses soft brightness pulses with depths of 0.35 near the sphere and 0.2 in the far field. Undistorted line spacing is capped to at least 8 buffer pixels.
- The sphere is remeasured after explicit font loading on resize, route change, hover, and scroll. Canvas text metrics supply its visual diameter; `getBoundingClientRect()` supplies its layout anchor. It uses the home `o`, a subpage title period, or a hovered project marker.
- Smooth radial-elliptical guards cap lines under text at 12% brightness. There is no rectangular text mask, tile boundary, CSS canvas mask, or inactive-sphere wake; small subpage anchors use a wide smooth wake onset.
- The cursor radius and gain are 1.8× the previous values. Its dim wake trails opposite its smoothed direction.
- Click/tap creates an expanding 1.2-second ring pulse, capped at three concurrent pulses.
- Scroll velocity boosts flow speed and eases back to the base speed.
- After three seconds of desktop inactivity, a virtual pointer follows a slow figure-8. Real pointer movement cancels it.
- Coarse pointers have no cursor doublet; the flow angle drifts by ±4° instead.
- `prefers-reduced-motion` disables animation, pointer effects, and pulses and renders only when a static redraw is needed.

## Performance

The canvas renders at native resolution: `buffer = round(cssSize * min(devicePixelRatio, 2))`, so 1 buffer pixel equals 1 physical screen pixel and the CSS size matches `buffer / DPR` exactly. Undistorted streamline spacing is capped to at least 8 buffer pixels. On hardware renderers, a 90-frame average above 22 ms drops to a whole divisor of 2 (never fractional); software renderers never adapt, and divisor changes are rechecked after resize or DPR change. Divisor changes and buffer reallocations are frozen for 600 ms around route transitions. Rendering pauses in hidden tabs.

Runtime diagnostics are available in the browser console:

```js
__bgInfo()    // shader link and WebGL error state
__bgMetrics() // GPU, sizes, scale, frame samples, sphere, and interaction state
__bg          // live tunables
__bgState     // current cursor state
```

## Fonts

The site uses open-license Fontsource assets, copied locally so there are no external requests:

- Display: `@fontsource/syne`, latin 800 (`fonts/display.woff2`).
- UI: `@fontsource/familjen-grotesk`, latin 400 and 500 (`fonts/ui.woff2`, `fonts/ui-medium.woff2`).
- Both SIL Open Font License texts are included in `fonts/`.

To replace a face without touching CSS, use the conversion helper with a stable role:

```bash
./fonts.sh display /path/to/replacement.otf
./fonts.sh ui /path/to/replacement.ttf
./fonts.sh ui-medium /path/to/replacement-medium.ttf
```

The script accepts any `.otf`/`.ttf`, writes `fonts/<role>.woff2`, and uses FontTools with Brotli. If those Python packages are unavailable, it creates an isolated project `.venv` for them.

The display-font audit covers every character in `Dhoni`, `projects`, `writing`, `blog`, and the subpage periods: all are present in Syne's cmap. Root-absolute `/fonts/*.woff2` URLs avoid nested-route failures. Explicit `document.fonts.load()` calls and `document.fonts.ready` gate fitting and measurement. Local development adds a console error and red `font failed` tag if any required face fails.

## Route switching

- Nav `pointerdown`/`touchstart` listeners run in the capture phase and synchronously seed the shader ripple before any navigation work; the route swap is deferred 250 ms (or runs immediately with reduced motion) so the first ripple frames render first. Clicking the current route or another route during that window cancels the pending swap instead of leaving a stale timer.
- The switch path does uniform-only updates (no shader recompilation), freezes the adaptive scaler and buffer reallocations for 600 ms, batches all `getBoundingClientRect` reads in one pass before any writes, caches anchor rects per route (invalidated only on resize/font load), and never loads fonts inside the switch.
- Incoming pages fade in over 250 ms (`opacity`/`transform` only, `will-change` set) while the sphere springs to its new anchor in parallel.
- 4x-CPU-throttled Performance traces for home → projects → blog show no task over 50 ms on desktop (max ~4.3 ms) or mobile (max ~5.1 ms).

## Final captures and frame times

- `screenshots/home-1440x900.png` and `home-390x844.png`
- `screenshots/projects-1440x900.png` and `projects-390x844.png`
- `screenshots/blog-1440x900.png` and `blog-390x844.png`
- `screenshots/frame-times.json` — HTTP/font status, rendering path, frame metrics, anchors, alignment, and browser errors

Captures use the existing Python server and default headless Google Chrome/SwiftShader path with 60 frame samples. Idle is disabled and the desktop cursor is parked at `(1,1)` with zero doublet radius. Every capture completed with HTTP 200, loaded fonts, passing font checks, integer divisor 2, no JavaScript errors, failed requests, horizontal overflow, margin-fit error, or sphere-alignment error.
