# Vitrine — design system

This document fixes the rules the widget is built from. Everything in `package/contents/ui/` implements these rules; when changing the widget, update the system first and the code second.

## 1. Principles

1. **One question per level.** The card answers "what is busy right now, and how much?" first, "how much memory is in use?" second, and only then shows details (temperature, power, clocks, cache, swap).
2. **One hero.** In Standard and Extended the leading figure is NVIDIA GPU load: it comes first, is the largest, and in Standard it is the only block with a sparkline. Intel iGPU and memory are supporting rows with the same anatomy but a quieter voice.
3. **Colour means resource, not decoration.** Violet is always NVIDIA, blue is always Intel iGPU, green is always memory. Amber and red exist only as memory-pressure states. There are no palettes.
4. **Quiet surface.** One glass card, no nested panels. The preview backdrop is calm graphite so that only data carries colour.
5. **Every element has a job.** No decorative medallions, rings or unlabelled columns. A coloured dot is the resource key, a meter is a share, a sparkline is history, and everything else is text.
6. **Readability beats density.** Labels, meta and state words are never smaller than 12 px (at scale 1); body text is 13 px; units next to figures may be 10.5–14 px. Secondary content is dropped in Compact instead of shrunk into illegibility.

## 2. Colour tokens (`VitrineTheme.qml`)

| Token | Dark | Light | Purpose |
| --- | --- | --- | --- |
| `ink` | `#F4F5F7` | `#0F172A` | main figures |
| `inkStrong` | ink 88 % | ink 86 % | values inside meta lines |
| `inkSecondary` | ink 68 % | ink 66 % | labels, units, meta, state words |
| `inkTertiary` | ink 42 % | ink 38 % | `·` separators |
| `track` | white 8 % | ink 8 % | meter tracks |
| `gpu` | `#A78BFA` | `#7C3AED` | NVIDIA GPU |
| `igpu` | `#60A5FA` | `#2563EB` | Intel iGPU |
| `memory` | `#34D399` | `#059669` | memory (normal) |
| `warning` | `#FBBF24` | `#D97706` | memory pressure "Elevated" |
| `critical` | `#F87171` | `#DC2626` | memory pressure "Critical" |

Surface: `glassTop → glassBottom` (dark `#1D1E26` 94 % → `#131419` 96 %; light `#FFFFFF` 90 % → `#F1F3F7` 93 %), edge `glassBorder` 9 %, sheen `glassSheen` 4 % (top 38 % only), shadow 40 % black offset 8 px.

Derived colours: the secondary meter segment (cache) is the resource colour at 32 % opacity (`fade(color, 0.32)`); sparkline fill runs 22 % → 0 %.

## 3. Typography

Typeface: `Noto Sans` (Plasma's system font). Scale at `s = 1`:

| Role | Size | Weight | Colour |
| --- | --- | --- | --- |
| Hero figure | 40 px (Extended 44) | DemiBold | `ink` |
| Hero unit | 17 px | Medium | `inkSecondary` |
| Supporting figure | 26 px (Extended 30) | DemiBold | `ink` |
| Supporting unit | 14 px | Medium | `inkSecondary` |
| Resource label, meta, state | 13 px | Medium / Normal | `inkSecondary` / state colour |
| VRAM row | 12.5 px | Normal / Medium | `inkSecondary` / `inkStrong` |
| Compact: figure / label | 21 px / 12.5 px | DemiBold / Medium | `ink` / `inkSecondary` |
| Pill: value / label / unit | 13.5 / 12 / 10.5 px | DemiBold / Medium | `ink` / `inkSecondary` |

Rules: figures and units share one baseline; the unit is always quieter and smaller than the figure; labels and meta align to the left and right edges respectively; labels and meta are at least 12 px, units next to figures at least 10.5 px.

UI words (`Memory`, `Cache`, `Swap`, `clock`, `Normal` …) come from `VitrineTheme.tr(ru, en)` and follow the system locale: Russian for `ru*`, English otherwise.

## 4. Rhythm and shape

- Spacing grid: 4 px (2, 3, 5, 8, 10, 12, 16, 18, 22, 24 px).
- Radii: card 26 px (Compact 22), meters — half their height, dot — circle.
- Padding: Standard 24 × 22, Extended 28 × 26, Compact 16 × 14, pill 12 × height.
- Meters: hero 8 px, supporting row 6 px, VRAM 4 px; one track colour for all.
- Gap between blocks: Standard 18 px, Extended 24 px; between Compact rows 12 px.
- Shadow margin: 18 px (Standard), 20 px (Extended), 10 px (Compact) — part of the widget footprint.

## 5. Components

| Component | File | Job |
| --- | --- | --- |
| `GlassBackground` | `GlassBackground.qml` | card surface: gradient, edge, top sheen, shadow |
| `MetricBlock` | `MetricBlock.qml` | one resource: label row (dot + name, meta on the right), figure row (number + unit + state word, sparkline on the right), meter, optional VRAM row |
| `Meter` | `Meter.qml` | thin track + main segment + secondary segment (cache) |
| `Sparkline` | `Sparkline.qml` | last 60 samples (0…1): 2 px line, area fill, dot on the newest sample |
| `PillEntry` (in `VitrinePill.qml`) | `VitrinePill.qml` | dot + short label + value + unit |
| `CompactRow` (in `CompactLayout.qml`) | `CompactLayout.qml` | Compact row: label left, figure right, meter underneath |

`MetricBlock` has two typographic levels: `hero` (larger figures, 8 px meter, VRAM row) and supporting; in Extended the supporting blocks also get a sparkline and a 30 px figure (`hero: true`, `valuePx: 30`).

## 6. Formats

| Format | Size (with shadow) | Content |
| --- | --- | --- |
| **Compact** | 280 × 190 | essentials only: dot + name, figure on the right, meter. No meta, no sparklines, no state word (the memory colour shows pressure) |
| **Standard** (default) | 504 × 384 | NVIDIA: hero 40 px, meta `t °C · W · clock ...`, meter, VRAM row, 60 s sparkline; Intel iGPU: 26 px row, meta `clock ...`, meter; Memory: `used / total GB`, state word, meta `Cache · Swap`, used + cache meter |
| **Extended** | 656 × 444 | the same stack at 44 / 30 px, sparklines on all three blocks, memory clock added to the NVIDIA meta |
| **Pill** (panel) | panel height | `● GPU 34%  ● VRAM 31%   ● iGPU 12%   ● RAM 25%` in a glass capsule. GPU load and VRAM fill are grouped (10 px) as one violet pair — VRAM belongs to the discrete GPU; the other resources are 15 px apart. Click opens Standard in a popup |

The format is picked from the card size (without shadow): Extended when `min(w/616, h/404) ≥ 0.90`, Standard when `min(w/468, h/348) ≥ 0.86`, otherwise Compact. Inside a format every dimension is multiplied by `s` (0.60…1.80), so the card keeps its proportions while resized.

## 7. States

- **Loading.** Until sensors report values, figures show `—` and meters are empty; GPU blocks appear once their names are resolved (at most 1.6 s).
- **Unavailable.** If the hardware does not expose a reading (iGPU temperature or power, a clock), the meta item is simply absent — never a zero.
- **Memory pressure.** 0 — "Normal" (green), 1 — "Elevated" (amber, PSI ≥ 10 %), 2 — "Critical" (red, PSI ≥ 40 %; without PSI, by used share 78 % / 92 %). The memory dot, state word and meter colour change together.
- **Motion.** Meters and sparklines ease to new readings (`SmoothedAnimation`, 650 ms); disabled by the "Animate readings" setting.

## 8. Not allowed

- Adding palettes or recolouring resources "for beauty".
- Using a resource colour for state, or a state colour for decoration.
- Bringing back medallion icons, rings or unlabelled columns.
- Showing more than one equal hero inside a format.
- Shrinking labels or meta below 12 px to fit more data: extra data belongs in Extended or is hidden.
