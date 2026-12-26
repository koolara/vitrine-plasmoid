# Vitrine

**A quiet glass monitor for your KDE Plasma desktop.** NVIDIA GPU and Intel iGPU load, VRAM, temperature, power, clocks and memory — in one calm card that adapts to the space you give it.

**English** · [Русский](README.ru.md) · [Design system](DESIGN.md) · [Latest release](https://github.com/koolara/vitrine-plasmoid/releases/latest)

[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6.x-1d99f3?logo=kde&logoColor=white)](#requirements)
[![Qt 6](https://img.shields.io/badge/Qt-6-41cd52?logo=qt&logoColor=white)](#requirements)
[![Wayland tested](https://img.shields.io/badge/Wayland-tested-ffbc00?logo=wayland&logoColor=black)](#requirements)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/koolara/vitrine-plasmoid?display_name=tag)](https://github.com/koolara/vitrine-plasmoid/releases/latest)

![Vitrine — Compact, Standard and Extended formats](screenshots/preview.png)

A native KDE Plasma 6 widget written in QML/Qt 6. No Electron, no background daemons, no root, no extra packages. All readings come from `ksystemstats`, the same source KDE's own System Monitor uses.

On a real desktop (CachyOS, Plasma 6.8.4, Wayland):

![Vitrine on a desktop](screenshots/desktop.png)

In a panel it folds into a glass pill — `● GPU 34%  ● VRAM 31%` (grouped in NVIDIA violet), `● iGPU 12%`, `● RAM 25%` — and opens the full card on click:

![Vitrine in a panel](screenshots/panel.png)

## Why Vitrine

- **One hero, clear hierarchy.** In Standard and Extended the NVIDIA GPU leads: larger figure, the only sparkline in Standard, its own VRAM row. Intel iGPU and memory are supporting rows of the same anatomy; secondary details sit in quiet 13 px meta lines.
- **Colour means resource, never decoration.** NVIDIA is always violet, Intel iGPU always blue, memory always green. Amber and red exist only as memory-pressure states. No palettes, no recolouring between sizes.
- **Three formats, one system.** Compact, Standard and Extended are built from the same components (`MetricBlock`, `Meter`, `Sparkline`), plus the panel pill. See [`DESIGN.md`](DESIGN.md) for tokens, typography, spacing and rules.
- **Honest numbers.** Values shown are exactly what ksystemstats reports; a reading the hardware does not provide is hidden or shown as `—`, never as zero. Labels such as `clock`, `memory`, `VRAM`, `Cache`, `Swap` make every figure self-explanatory.
- **Calm by default.** One graphite (or white) glass sheet, thin meters, 60-second sparklines with no axes, UI words in English or Russian following the system language.

## Formats

| Format | Size (with shadow) | What is inside |
| --- | --- | --- |
| **Compact** | 280 × 190 | only the essentials: NVIDIA GPU, Intel iGPU, memory — label, figure and meter |
| **Standard** (default) | 504 × 384 | NVIDIA hero (40 px) with `54 °C · 55 W · clock 1.46 GHz`, usage meter, `VRAM 4.3 / 8 GB` row and a 60 s sparkline; Intel iGPU and Memory as 26 px rows with meta (`clock`, `Cache · Swap`), memory state (`Normal` / `Elevated` / `Critical`) and a used + cache meter |
| **Extended** | 656 × 444 | the same stack at 44 / 30 px, sparklines on all three blocks, memory clock added to the NVIDIA meta |
| **Pill** | panel height | `● GPU 34%  ● VRAM 31%   ● iGPU 12%   ● RAM 25%` in a glass capsule — load and VRAM fill of the discrete GPU sit side by side in violet, the other two resources keep their colours; click opens Standard in a popup |

The format is chosen automatically from the card size, and every dimension scales with `s` (0.60–1.80) inside a format, so the card keeps its proportions while resized. See [DESIGN.md](DESIGN.md) for the exact rules.

## Requirements

| | |
| --- | --- |
| **Desktop** | KDE Plasma 6. Tested on Plasma 6.8.4, KWin, Wayland. X11 is expected to work but has not been tested. |
| **Qt** | Qt 6.8+ (tested on 6.12.1): Qt Quick, Qt Quick Effects (`MultiEffect`), `org.kde.ksysguard.sensors` QML module. |
| **Plasma components** (already part of Plasma) | `plasma-workspace`, `libksysguard` (sensor QML module), `ksystemstats` (`plasma-ksystemstats.service`, D-Bus activated on first use), `kpackagetool6` from `kpackage` for installation. |
| **GPUs** | A discrete NVIDIA GPU on the proprietary driver (ksystemstats' GPU plugin; tested on GeForce RTX 3070 Laptop) plus a second GPU such as Intel iGPU (i915; tested Iris Xe, Alder Lake-P) or AMD, labelled by its name. Without a second GPU the iGPU row is simply hidden. |
| **Privileges** | None. No root, no sudo, no helper scripts. |
| **Packages on Arch / CachyOS** | `libksysguard`, `ksystemstats`, `kpackage` (in `extra`). On other distributions install the equivalents that provide `org.kde.ksysguard.sensors` and `kpackagetool6`. |

## Install

### From a release

Download `vitrine-1.0.0.plasmoid` from the [latest release](https://github.com/koolara/vitrine-plasmoid/releases/latest) and install it:

```bash
kpackagetool6 --type Plasma/Applet --install ~/Downloads/vitrine-1.0.0.plasmoid
```

### From source

```bash
git clone https://github.com/koolara/vitrine-plasmoid.git
cd vitrine-plasmoid
make install            # kpackagetool6 --type Plasma/Applet --install package
```

### Add it to the desktop or panel

- **Desktop:** right-click the desktop → **Enter Edit Mode** → **Add Widgets…** → search for **Vitrine** → drag it onto the desktop.
- **Panel:** the same way, drag **Vitrine** onto the panel. There it becomes the pill; click it to open the full card in a popup. Use **Panel Settings** to change the panel thickness (the pill scales with it).
- **Resize on the desktop:** in Edit Mode, hover the widget and drag the handles at its edges or corners. Around 280 × 190 it is Compact; at 504 × 384 it switches to Standard; from 656 × 444 it becomes Extended.
- **Update after `git pull`:** `make upgrade`, then restart the shell so it reloads QML: `systemctl --user restart plasma-plasmashell.service`.
- **Uninstall:** `make uninstall` (or `kpackagetool6 --type Plasma/Applet --remove io.github.koolara.vitrine`).

## Settings

Right-click the widget → **Configure Vitrine…**:

| Setting | Values | Default |
| --- | --- | --- |
| **Glass** | Dark / Light | Dark |
| **Refresh** | Every second / 2 seconds / 5 seconds | 1 s |
| **Show the Intel iGPU row** | on / off | on |
| **Animate readings** | on / off | on |

UI words follow the system language (English or Russian). Sensor names in ksystemstats come already localised by Plasma.

## How it works

```
ksystemstats  ──D-Bus──▶  org.kde.ksysguard.sensors (Sensor)  ──▶  SensorHub.qml  ──▶  layouts
(polls hardware)          one Sensor per reading                  derived values,       VitrineCard:
                                                                  60-sample history     Compact / Standard / Extended
```

- **Data sources.** No custom helper binary or script. `SensorHub.qml` declares `Sensors.Sensor` objects; ksystemstats is started by D-Bus on first use.

| Reading | Sensor id |
| --- | --- |
| NVIDIA / GPU usage, VRAM used, VRAM total | `gpu/gpuN/usage`, `gpu/gpuN/usedVram`, `gpu/gpuN/totalVram` |
| GPU temperature, core clock, memory clock, power | `gpu/gpuN/temperature`, `gpu/gpuN/coreFrequency`, `gpu/gpuN/memoryFrequency`, `gpu/gpuN/power` |
| GPU names (used for discovery) | `gpu/gpuN/name` |
| iGPU / second GPU usage, clock | `gpu/gpuN/usage`, `gpu/gpuN/coreFrequency` |
| Memory used, total, cache | `memory/physical/used`, `memory/physical/total`, `memory/physical/cache` |
| Swap used, total | `memory/swap/used`, `memory/swap/total` |
| Memory pressure (PSI, some 10 s) | `pressure/memory/some10Sec` |

- **GPU discovery.** `gpu0…gpu3` names are read (`gpu/gpuN/name`): a name matching `nvidia|geforce|rtx|gtx|quadro|tesla` becomes the NVIDIA hero; the first remaining GPU matching `intel|iris|xe|arc|uhd|alder|radeon|amd` becomes the supporting row and is labelled *Intel iGPU* or *AMD GPU*. If names never arrive, the widget falls back to `gpu0` = discrete, `gpu1` = integrated.
- **Memory.** Used memory comes from `memory/physical/used`; cache is drawn as a lighter second segment after it (`fade(color, 0.32)`) and never spills past the track. Pressure state: PSI ≥ 10 % → *Elevated*, ≥ 40 % → *Critical*; if PSI is unavailable, 78 % / 92 % of used memory are used instead.
- **Sparklines.** `SensorHub.qml` keeps a 60-sample ring buffer per resource, sampled once per refresh tick. A flat zero GPU draws a flat line, not an empty chart.
- **Unavailable data.** If a sensor never reports a positive value (for example temperature or power of an integrated GPU), its meta item is omitted; a block with no data shows `—`. No zeros are invented.

## Project structure

```
vitrine-plasmoid/
├── DESIGN.md                     # design system: tokens, typography, components, formats, states
├── package/                      # the plasmoid (installed to ~/.local/share/plasma/plasmoids/io.github.koolara.vitrine)
│   ├── metadata.json
│   └── contents/
│       ├── config/{main.xml,config.qml}
│       └── ui/
│           ├── main.qml          # PlasmoidItem: compact + full representations
│           ├── FullRepresentation.qml, CompactRepresentation.qml
│           ├── VitrineCard.qml   # glass card, picks Compact / Standard / Extended
│           ├── StackedLayout.qml # Standard and Extended: NVIDIA → iGPU → memory
│           ├── CompactLayout.qml # Compact: three label–value–meter rows
│           ├── MetricBlock.qml   # resource block: label + meta, figure + state + sparkline, meter, VRAM row
│           ├── Meter.qml, Sparkline.qml, GlassBackground.qml
│           ├── VitrinePill.qml   # panel capsule
│           ├── VitrineTheme.qml  # colour tokens + UI words (en / ru)
│           ├── SensorHub.qml     # Sensors.Sensor, derived values, 60-sample history
│           ├── format.js         # number formatting
│           └── configGeneral.qml
├── dev/
│   ├── preview.qml               # design sheet: Extended, Standard (dark/light), Compact, pills
│   ├── MockHub.qml               # plausible readings and history for screenshots
│   └── shoot.sh                  # renders the sheet in a window and screenshots it with spectacle
├── screenshots/
├── Makefile
├── LICENSE
├── README.md · README.ru.md
```

## Development

No Plasma restart is needed to iterate on the design:

```bash
# Design sheet with simulated readings in a real window (glass effects included), saved with spectacle:
./dev/shoot.sh screenshots/preview.png 4.2

# English words on a non-English system:
LANG=en_US.UTF-8 LANGUAGE=en ./dev/shoot.sh /tmp/vitrine-en.png 4.2

# Live data from ksystemstats rendered offscreen to PNG (no glass in the offscreen backend, real numbers):
QT_QPA_PLATFORM=offscreen qml6 dev/preview.qml -- /tmp/vitrine-live.png 6000

# Build the .plasmoid archive for a release:
make package            # -> dist/vitrine-1.0.0.plasmoid
```

`./dev/shoot.sh` talks to KWin over D-Bus to focus the preview window and calls `spectacle`; it is only a development convenience.

## Troubleshooting

- **The card is empty or shows dashes right after adding.** ksystemstats is started by D-Bus on first request and needs a second to report its first readings. If it stays empty, check `systemctl --user status plasma-ksystemstats.service` and `journalctl --user -u plasma-ksystemstats.service -n 30`.
- **The iGPU row is missing.** Either *Show the Intel iGPU row* is off, or ksystemstats does not expose that GPU. Check what it reports: `gdbus call --session --dest org.kde.ksystemstats1 --object-path /org/kde/ksystemstats1 --method org.kde.ksystemstats1.allSensors | grep -o "gpu/gpu[0-9]*/[a-zA-Z]*" | sort -u`.
- **Changes to QML do not show up after `make upgrade`.** plasmashell caches loaded QML for the lifetime of the process; restart it: `systemctl --user restart plasma-plasmashell.service`.
- **The pill in the panel is too small or too large.** Its height follows the panel thickness; change it in panel Edit Mode → Panel Settings.
- **X11 session.** The widget only uses Qt Quick items needed nowhere from Wayland, so it should work, but it has only been tested on Wayland.

## Credits and license

- Visual direction and the original glass-panel idea: [ftop](https://github.com/Nongfsq/ftop) by Nongfsq (MIT). Vitrine started as a Plasma port of its look, then got its own design system ([`DESIGN.md`](DESIGN.md)), fixed resource colours and three-format structure.
- Everything in this repository is original QML and is released under the [MIT License](LICENSE).
