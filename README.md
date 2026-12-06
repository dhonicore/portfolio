# Dhoni — portfolio

A monochrome portfolio built as one static HTML file with local fonts and a raw-WebGL potential-flow background.

## Run

```bash
cd "/home/dhon1/portfolio website"
python3 -m http.server 8001
# open http://localhost:8001
```

There is no build step, framework, external font request, or runtime dependency. Routes are `/`, `/blog/`, and `/projects/`; legacy root hash links also work. The subpage entry points are symlinks to the single shared `index.html`.

## Structure

```text
.
├── index.html              # site, styles, routing, shader, and interactions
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

- The home viewport contains lowercase 15px navigation and text social links, the large `Dhoni` wordmark, and a two-line 17px bio draft above the name, marked `TODO` in the source.
- Each name letter has its own span. JavaScript measures the natural word width and sets an uncapped font size so it spans margin to margin. The hidden `o` reserves its glyph space and supplies the sphere anchor; the shader renders the shaded, ordered-dither sphere in its place.
- The display face is restricted to the name and section titles. UI copy is lowercase and uses the local UI face. Both fonts use `font-display: swap`; the display font is preloaded.
- Projects and writing remain available below the home viewport and through the subpage routes. Both project lists contain two visible TODO placeholders with sphere markers. There are no hero contrast panels, staggered reveals, role/status lines, CTA, or scroll cue.

## Flow renderer

The original closed-form physics is retained: a uniform stream plus a stationary doublet for the sphere and a second eased doublet for the pointer. Streamlines are iso-contours of the stream function, while velocity potential drives moving brightness pulses.

Rendering and interaction details:

- Streamlines have a 1.6 buffer-pixel solid core with 1 buffer-pixel smoothstep antialiasing at each edge. Their illumination is quantized to four levels while edge coverage stays continuous; there are no hard dash gaps or stream dithering.
- Bayer dithering is restricted to the sphere shading and its soft glow. Sphere shading is 25% brighter, nearby flow reaches full brightness over 2.5 sphere radii, and the far-field ambient floor is 0.25 on home and 0.06 on subpages.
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

The canvas backing store follows a 1.2-million-pixel budget: `scale = max(0.45, min(1, sqrt(1.2e6 / (cssWidth * cssHeight))))`. Canvas upscaling uses smooth image rendering so stream antialiasing remains visible. On hardware renderers, a 60-frame average above 20 ms multiplies scale by 0.9, never below 0.45. SwiftShader, llvmpipe, and other detected software renderers do not adapt. Rendering pauses in hidden tabs.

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

## Final captures and frame times

- `screenshots/home-1440x900.png` and `home-390x844.png`
- `screenshots/projects-1440x900.png` and `projects-390x844.png`
- `screenshots/blog-1440x900.png` and `blog-390x844.png`
- `screenshots/frame-times.json` — HTTP/font status, rendering path, frame metrics, anchors, alignment, and browser errors

Captures use the existing Python server and default headless Google Chrome/SwiftShader path with 60 frame samples. Idle is disabled and the desktop cursor is parked at `(1,1)` with zero doublet radius. Every capture completed with HTTP 200, loaded fonts, passing font checks, no JavaScript errors, failed requests, horizontal overflow, margin-fit error, or sphere-alignment error.
