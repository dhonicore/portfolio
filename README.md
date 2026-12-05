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

## Art animation (ball in motion, WebGL only)
- Ball travels a small slow closed loop: `C = C0 + dir*pathAx*sin(pathWx*t) + nrm*pathAy*sin(pathWy*t+pathPh)`
  (`±26px` along flow, `±14px` across, periods `~15s`/`~21s`) — clearly visible, stays home, no orbit look.
- Analytic velocity `V = dC/dt` drives the trail; no mouse, no interaction.
- Groove `staticPush:10.0` travels WITH the ball, so lines bend around it as it moves (reference brought to life).
- Wake only behind the ball (`max(-alongV,0)`), narrow (`wakeWidth:55`), extends `~110px`, ripple
  `sin(behind*wakeFreq-t*wakeSpeed)` flows away from the ball; gated to zero beyond `180–320px` so the far background is bit-stable.
- Bow compression ahead (`bowAmp:2.0`) reinforces direction; both scale with speed but never snap to zero (no pulsing).
- Ball spins while travelling: `th = t*rotSpeed + dot(C-C0,dir)*rollK` (`0.45 rad/s` + rolling coupling); lighting fixed, detail rotates.
- Removed: fixed-sphere look AND the old global travelling waves (`flowAmp/wave` across whole image) — that was the "whole art moves weird" effect.
- Dithering untouched: 4x4 Bayer on `gl_FragCoord.xy/dpr`, threshold `(.5-.2)`, `step()` grayscale.
- Tune live: `__art.pathAx=0` (freeze path), `__art.wakeAmp=0` (no trail), `__art.rotSpeed=0.8`, etc.

## Art lab (temporary, does not touch the homepage)
- `art-lab.html` + `lab-texture.webp` (texture bytes extracted from the homepage's inline data URI; `index.html` unchanged).
- Open: `http://localhost:8001/art-lab.html?exp=1` (roller) · `?exp=2` (conveyor) · `?exp=3` (procedural). Tabs/buttons or keys 1/2/3 switch live.
- Controls (lab only): Speed, Sphere size, Reflection, Contrast, Line flow, Dithering on/off.
- Recordings: `screenshots/lab-exp{1,2,3}-1280x800.mp4` (+ `.webm`), stills `screenshots/lab-exp{1,2,3}.png`.

## Verification
- `curl -I http://localhost:8001/` → 200
- Desktop + mobile screenshots in `screenshots/`
- No console errors expected (WebGL fallback hides canvas if unavailable)
