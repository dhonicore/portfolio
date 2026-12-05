# Portfolio Website — Baseline (v7 prototype)

Minimal, premium, monochrome personal portfolio for Dhoni Venkatesh.

## Status
Baseline preserved. No redesign yet. Visual appearance unchanged from `portfolio v7.html`.

## Stack (intentionally minimal)
- Static **HTML + inline CSS + inline JS** — no framework, no build step, no dependencies.
- Rendering: **WebGL (raw, no Three.js)** fullscreen-quad shader + embedded WebP flow-line texture.
- Routing: hash routing (`#home` / `#blog` / `#projects`), no router library.
- Dev server: any static server (e.g. `python3 -m http.server`).

Why: the actual prototype is a single self-contained file (~9 KB code + ~160 KB base64 texture).
A framework or bundler adds cost with zero benefit at this stage.

## Project structure
```
.
├── index.html                 # Working copy (byte-identical to baseline for now)
├── originals/
│   └── portfolio-v7.html      # Immutable baseline prototype — do not edit
├── screenshots/
│   ├── baseline-desktop.png   # 1440×900 verification capture
│   └── baseline-mobile.png    # 390×844 verification capture
├── README.md
└── .gitignore
```

## Run locally
```bash
cd "/home/dhon1/portfolio website"
python3 -m http.server 8001
# open http://localhost:8001
```

## Design intent (locked for iteration)
- Minimal, premium, monochrome.
- Tame Impala Currents-inspired animated background.
- Metallic sphere with flowing, dynamically distorted lines.
- Continuous smooth motion, no cursor interaction.
- Genuine Bayer dithering, grayscale, 1px grid, threshold 0.20.
- Artwork fades into black before profile content.
- No separate artwork container / borders / glassmorphism (aspirational — see Findings).
- Layout: social links top, profile middle, Home / Blog / Projects nav bottom.

## Typography candidates (not final)
Mifolks, Gusom, Paper, Acrobar, Madink, Dorlan, New Black, Geist, Inter.
Current code references `Geist, Inter, Arial` but loads no webfonts (falls back to system/Arial).

## Art animation (refined, WebGL only)
- Sphere fixed at `C=(369,452)` — orbital `dir*50*s` and `vel`-coupled push/ripple removed.
- Static groove `staticPush:10.0` preserves the original bend of lines around the ball.
- Flow: travelling waves `dir*(sin(along*flowFreq-t*flowSpeed)*flowAmp + ...)` + perpendicular `cos(...)*sideAmp` — illusion of forward drift, no net deformation.
- Sphere rotation: turntable around Y at `rotSpeed:0.25 rad/s`; diffuse/spec/rim/env lighting stays fixed, only `bands+flakes` detail rotates — coherent, natural.
- Dithering untouched: 4x4 Bayer on `gl_FragCoord.xy/dpr`, threshold `(.5-.2)`, `step()` grayscale.
- Tune live in console: `__art.flowAmp=0`, `__art.rotSpeed=0.6`, etc. Keys: `flowAmp FlowSpeed flowFreq flowAmp2 sideAmp sideSpeed rotSpeed staticPush`.

## Verification
- `curl -I http://localhost:8001/` → 200
- Desktop + mobile screenshots in `screenshots/`
- No console errors expected (WebGL fallback hides canvas if unavailable)
