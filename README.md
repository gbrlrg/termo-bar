<p align="center">
  <img src="docs/imagens/icone.png" width="128" alt="TermoBar icon">
</p>

<h1 align="center">TermoBar</h1>

<p align="center">
  <b>Find out which app is heating up your Mac — in watts, with history.</b>
</p>

<p align="center">
  <a href="https://github.com/gbrlrg/termo-bar/releases/latest"><img src="https://img.shields.io/github/v/release/gbrlrg/termo-bar?label=download&color=7b3ff2" alt="Download the latest release"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B-black?logo=apple" alt="macOS 15 or later">
  <img src="https://img.shields.io/badge/Apple%20Silicon-only-black" alt="Apple Silicon only">
  <a href="https://github.com/gbrlrg/termo-bar/actions/workflows/ci.yml"><img src="https://github.com/gbrlrg/termo-bar/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-PolyForm%20Noncommercial-blue" alt="PolyForm Noncommercial license"></a>
</p>

<p align="center">
  <b>English</b> · <a href="README.pt-BR.md">Português</a>
</p>

TermoBar is a native menu bar app for Apple Silicon Macs. It shows the chip temperature in the menu bar and, when you click it, lines that temperature up with the energy each app is using: you see the spike on the chart and, right below, the app that caused it.

Unlike Activity Monitor's "Energy Impact", which is a relative score, TermoBar shows **real watts**, read from the kernel's energy counters, with CPU and GPU split apart and up to 90 days of history.

<p align="center">
  <img src="docs/imagens/barra.png" width="200" alt="Temperature in the menu bar">
</p>

<p align="center">
  <img src="docs/imagens/popover-claro.png" width="360" alt="Popover, light theme">
  &nbsp;&nbsp;
  <img src="docs/imagens/popover-escuro.png" width="360" alt="Popover, dark theme">
</p>

> [!NOTE]
> The software is provided as is, without warranty; see the [license](LICENSE). Found a problem? [Open an issue](https://github.com/gbrlrg/termo-bar/issues).

## Install

1. Download `TermoBar-<version>.dmg` from the [latest release](https://github.com/gbrlrg/termo-bar/releases/latest) and open it.
2. Drag **TermoBar** to **Applications** and open it from there. The temperature appears in the menu bar.

Requires an Apple Silicon Mac with macOS 15 or later. The app and the DMG are signed with a Developer ID and notarized by Apple, so they open without Gatekeeper warnings.

From version 1.3.0 on, TermoBar updates itself: it checks GitHub for new versions (you choose whether it does this automatically) and only installs an update whose signature checks out. To update from 1.2.0 or earlier, download the new version and replace the app in Applications. Your history and settings are kept.

## What it shows

- **Chip temperature in the menu bar**, in °C or °F, with or without a decimal place, alone or with watts or fan speed, and optionally with an icon next to each value (thermometer, bolt, fan).
- **macOS thermal state** — from *Normal* to *Throttling* — straight from the kernel's thermal pressure.
- **Temperature chart**, with the line colored by the temperature itself and throttling periods highlighted.
- **Fan**: speed in rpm, whether it's stopped or spinning, and a chart of when it spun, on the same time axis. On Macs with a fan, such as the MacBook Pro and Mac mini; the MacBook Air has none.
- **Energy per app** as stacked bars, on the same time axis as the temperature.
- **"Apps heating up the most" ranking**: average watts, share of energy, whether the GPU dominates, and a timeline of when each app was open and drawing power.
- **Each app's processes, right now**: click an app to see which of its processes are drawing power, with a readable name, project and how long they've been running (e.g. *wrangler · dev · my-site*, *Swift tests*, an app in the Simulator). From there you can also quit the app.
- **Clickable badges**: thermal state, fan and battery open a detail card (share of the period throttled, fan peak, maximum capacity and cycles).
- **Battery** on laptops: charge, temperature, whether it's charging, and the time left on battery or to full charge. The time left is an estimate from the last minutes of use, shown only after a few minutes of measuring.
- **Low Power Mode**: shows when it's on and suggests it when the Mac is under thermal pressure, with a shortcut to the Battery settings.
- **Time ranges** of 15 min, 1 h, 24 h and 7 days.
- **Alerts** for high temperature, throttling and apps using too much power.
- **CSV export** with CPU and GPU per app and the fan speed, reading by reading.
- **Widget** for the desktop and Notification Center, with the temperature and the apps heating up the most.
- **Shortcuts and Siri**: "Get Mac Temperature" and "Get App Heating Up the Most" actions.
- **English and Portuguese**, following your Mac's language.

Hovering over the charts shows the values at that moment; hovering over an app highlights its color in the energy chart, and clicking it opens its processes.

## How each number is measured

Accuracy is the core of TermoBar. None of the measurements below needs an administrator password.

```mermaid
flowchart LR
    subgraph Kernel and hardware
        HID["HID sensors<br/>PMU tdie1…14"]
        RU["proc_pid_rusage<br/>ri_energy_nj"]
        IOR["IOReport<br/>GPU Energy"]
        AGX["IORegistry<br/>AGXDeviceUserClient<br/>accumulatedGPUTime"]
        RESP["responsibility_get_pid_<br/>responsible_for_pid"]
        TP["notify<br/>thermalpressurelevel"]
        SMC["AppleSMC<br/>F0Ac"]
    end
    HID -->|"1 Hz, median filter"| T["Temperature<br/>average and hottest spot"]
    RU -->|"nJ per process"| CPU["CPU W per process"]
    IOR -->|"total energy"| GPU["GPU W per process"]
    AGX -->|"split by GPU time"| GPU
    CPU --> APP["W per app"]
    GPU --> APP
    RESP -->|"groups helpers under the app"| APP
    TP --> TH["Throttling"]
    T --> DB[("SQLite<br/>24 h detailed + per-minute summary")]
    APP --> DB
    TH --> DB
    SMC -->|"1 Hz"| FAN["Fan rpm"]
    FAN --> DB
```

| Data | Source | How it's handled |
|---|---|---|
| **Chip temperature** | SoC die sensors (`PMU tdie*`) via `IOHIDEventSystemClient` | Read every second. Readings outside 10–130 °C or more than 25 °C off the median are discarded. Each record stores the average of the interval's readings (removes noise) and, separately, the hottest sensor (doesn't hide spikes). |
| **CPU per app** | The energy counter the kernel keeps for each process (`proc_pid_rusage`, `ri_energy_nj`) | Physical nanojoules — not Activity Monitor's relative "Energy Impact". The difference between two readings divided by the elapsed time gives watts. |
| **GPU per app** | Total GPU energy (`IOReport`, *GPU Energy* channel) + each process's GPU time (`AGXDeviceUserClient` → `accumulatedGPUTime`) | Energy is split in proportion to GPU time. WindowServer gets a correction (see below). |
| **Grouping by app** | `responsibility_get_pid_responsible_for_pid` | Each process counts toward the app responsible for it, as in Activity Monitor: browser helpers go to the browser, compilers launched from a terminal go to the terminal. |
| **Fan** | System Management Controller (SMC keys `F0Ac`, `F0Mn`, `F0Mx`) via `AppleSMC` | Read every second, without root. Each record stores the average of the fans over the interval. Below 100 rpm it counts as stopped. |
| **Throttling** | `com.apple.system.thermalpressurelevel` notification | Five levels (nominal, moderate, heavy, critical, sleeping). From *heavy* on, macOS lowers the chip's frequency. |
| **Open and active apps** | `NSWorkspace` | Apps with a window/Dock icon and the frontmost app in each record. |

### The WindowServer correction

The GPU time macOS records includes time spent waiting in the queue. When another process keeps the GPU busy, WindowServer's time (it draws the screen) nearly triples without it using more energy — and a naive split would hand it almost half of the power actually used by whoever is driving the GPU.

TermoBar learns how much the GPU uses when only WindowServer is active and, under contention, caps WindowServer's share at 1.5× that value. The rest goes to the competing processes, in proportion to each one's GPU time.

### Validation

Measured on a MacBook with an Apple M5 running macOS 27:

| Test | Result |
|---|---|
| One performance core at 100% (`yes > /dev/null`) | **6.6 W** of CPU attributed to the process |
| Metal compute loop saturating the GPU (~17 W) | Naive split: 1.6–2.8 W for the workload and 8–13 W for WindowServer. **With the correction: 13–16 W for the workload and 1.5 W for WindowServer** |
| GPU energy counter lag | None: it rises and falls within the same half second as the load |
| TermoBar's own usage | **0.6%** of one core on average, under 5 mW; about 1.5% while the popover is open |

### Known limits

- **CPU** for processes running as another user (kernel, WindowServer, root daemons) can't be read without privileges and is left out. Their **GPU** usage is counted.
- On macOS 27, IOReport without root only reports **GPU** energy; CPU and Neural Engine come back as zero. That's why CPU comes from the per-process counter.
- GPU per app is a corrected split, not a direct reading: macOS doesn't expose GPU energy per process.

## Settings

<p align="center">
  <img src="docs/imagens/ajustes-sensores.png" width="420" alt="Settings: live sensors">
  &nbsp;
  <img src="docs/imagens/ajustes-precisao.png" width="420" alt="Settings: how we measure">
</p>
<p align="center">
  <img src="docs/imagens/ajustes-alertas.png" width="420" alt="Settings: alerts">
  &nbsp;
  <img src="docs/imagens/ajustes-barra.png" width="420" alt="Settings: menu bar">
</p>

Tab names below are the English ones; the Portuguese names are in parentheses.

| Tab | Options |
|---|---|
| **General** (Geral) | Open at login, automatic update checks, displayed temperature (chip average or hottest spot), unit (°C/°F), decimal places, recording interval (2/5/10 s) |
| **Menu bar** (Barra de menus) | Icon only, temperature only, temperature and watts, or temperature and fan speed, optionally with icons next to the values; show only the icon while cool |
| **Alerts** (Alertas) | Temperature above a threshold for 30 s; throttling; an app above X W on average for N minutes (on battery, the alert says how much charge it takes per hour) |
| **Sensors** (Sensores) | Live reading of each fan, with its minimum and maximum; of each chip sensor, with a readable name and whether it counts toward the average; and of the other sensors (board, battery, ambient light) |
| **Data** (Dados) | Retention (7/30/90 days), CSV export, show in Finder, delete history |
| **Accuracy** (Precisão) | The methodology above, inside the app |
| **About** (Sobre) | Version, a link to the releases on GitHub, a button that copies system info for support requests and the third-party licenses |

## History and privacy

Everything stays on your Mac, in `~/Library/Application Support/TermoBar/history.sqlite`:

- **Detailed readings** (one record every 2–10 s) for 24 hours.
- **Per-minute summary** for the chosen period (7, 30 or 90 days).

The widget reads a small summary (current temperature and the top three apps) that the app writes to `~/Library/Group Containers/F22LFNZSAZ.br.com.gbrlrg.termobar`.

No data leaves your computer. There's no telemetry and no account. The only connection is the update check, which reads the list of releases on GitHub.

## Security

- **Signed and notarized**: the app and the DMG carry a Developer ID signature and Apple's notarization ticket, and the app runs with the macOS hardened runtime, which blocks code injection and unsigned libraries.
- **Verified updates**: Sparkle only installs an update whose EdDSA signature matches the public key built into the app, downloaded over HTTPS from GitHub.
- **Least privilege**: no administrator password, no helper, no kernel extension. The widget runs in the App Sandbox and only reads the summary the app writes for it.
- **Local data protected**: the history folder is readable only by your user; every value goes into SQLite as a bound parameter, never spliced into SQL; *Delete history* compacts the file so deleted rows don't linger on disk.
- **Safe CSV**: process names that start with `=`, `+`, `-` or `@` are neutralized so they don't run as formulas when the export is opened in a spreadsheet.
- **Reviewed against the [OWASP Top 10 (2025)](https://top10.owasp.org/2025/)** categories that apply to a local desktop app (supply chain, integrity, injection, misconfiguration).

Found a vulnerability? Please report it privately through [GitHub's security advisories](https://github.com/gbrlrg/termo-bar/security/advisories/new) instead of a public issue.

## FAQ

**Why isn't it on the Mac App Store?**
To measure each app's energy, TermoBar reads other processes' counters and uses private macOS APIs. The App Store requires the App Sandbox, which blocks both.

**Does it need an administrator password or a helper?**
No. Everything is read as a regular user; nothing is installed outside the app itself.

**How much battery does it use?**
0.6% of one core on average, under 5 mW. About 1.5% while the popover is open.

**Why does the temperature differ from another app's?**
Each app picks different sensors. By default TermoBar shows the average of the chip's die sensors, which is the most stable; in Settings › General you can switch to the hottest spot, which reacts faster to spikes. The Sensors tab shows every reading.

**Does the fan show up on every Mac?**
Only on Macs that have one, such as the MacBook Pro and Mac mini. On the MacBook Air, which has none, TermoBar hides it. The MacBook Pro turns its fan off when the chip is cool, and it shows as stopped; on the Mac mini it usually spins all the time, at its minimum speed.

**How do I add the widget?**
Right-click the desktop › Edit Widgets…, search for TermoBar and pick the small or medium size. The widget refreshes when the temperature or the top app changes; macOS limits how often widgets redraw, so it isn't second by second like the menu bar.

**How do I use it with Shortcuts and Siri?**
The "Get Mac Temperature" and "Get App Heating Up the Most" actions show up in the Shortcuts app, under TermoBar, with no setup. You can also ask Siri, for example "Mac temperature in TermoBar".

**How do updates work?**
TermoBar uses [Sparkle](https://sparkle-project.org), the standard update framework for Mac apps outside the App Store. It reads the list of releases on GitHub and only installs an update whose EdDSA signature matches the key built into the app, and which is signed by the same Apple developer. When an automatic check finds a new version, an "Update" button appears at the bottom of the popover. You can also check by hand in the popover's Settings menu › Check for Updates…

**Does it work on Intel Macs?**
No. The sensors and counters it uses only exist on Apple Silicon.

**Why do some system processes show no CPU?**
macOS doesn't let a regular app read the CPU energy of processes owned by other users, such as the kernel and WindowServer. Their GPU usage is counted. See [Known limits](#known-limits).

## Uninstall

1. If it opens at login, turn that off first (Settings › Open at login).
2. Quit TermoBar: click the temperature in the menu bar, then Settings › Quit TermoBar.
3. Delete `TermoBar.app` from Applications.
4. To also delete the history and settings:

```sh
rm -rf ~/Library/Application\ Support/TermoBar
rm -rf ~/Library/Group\ Containers/F22LFNZSAZ.br.com.gbrlrg.termobar
rm -rf ~/Library/Caches/br.com.gbrlrg.termobar
defaults delete br.com.gbrlrg.termobar
```

## Building from source

Requires an Apple Silicon Mac, Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is generated from `project.yml`.

```sh
brew install xcodegen
xcodegen generate
xcodebuild test -project TermoBar.xcodeproj -scheme TermoBar -destination 'platform=macOS,arch=arm64'
xcodebuild -project TermoBar.xcodeproj -scheme TermoBar -configuration Release -derivedDataPath build build
open build/Build/Products/Release/TermoBar.app
```

The pure logic (aggregation, ranking, alerts, GPU split, sensor filtering, SMC decoding, SQLite history, CSV, preferences and every on-screen text) lives in types without AppKit or SwiftUI and is covered by more than 200 unit tests (Swift Testing). CI runs `swift-format` and the tests on every pull request.

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) (in Portuguese) for distribution, localization, architecture and debug tools.

Architecture, integrations and libraries (in Portuguese): [docs/arquitetura.md](docs/arquitetura.md), [docs/integracoes.md](docs/integracoes.md) and [docs/bibliotecas.md](docs/bibliotecas.md).

## License

The code is available under the [PolyForm Noncommercial 1.0.0](LICENSE) license: you may use, study, modify and redistribute TermoBar for **noncommercial** purposes (personal use, study, research, nonprofit organizations and public institutions). Commercial use is not allowed without written permission.

Because of this restriction, TermoBar is *source-available*, not open source as defined by the OSI.

TermoBar includes [Sparkle](https://github.com/sparkle-project/Sparkle) (MIT license) for updates. Its license comes with the app, in Settings › About › Third-Party Licenses.

Copyright © 2026 Gabriel Rigon.
