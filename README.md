# Ultra Face Studio (Atelier Mihaela)

> **Open-Source Apple Watch Ultra Timepiece App & 410×502 Photos Watch Face Studio for iOS 17+ & watchOS 10+**  
> Built by **BitForge Labs** ([bitforge-labs.co.uk](https://bitforge-labs.co.uk))

**Ultra Face Studio** pairs a native **watchOS 10+** luxury analog timepiece app with an **iOS 17+** iPhone Companion Studio, letting you customize dial colorways, numerals, GMT time zones, and monograms live over `WatchConnectivity` — or export native `410×502` Photos Watch Face wallpapers directly to Apple Photos.

---

## Features

- **4 Curated Luxury Palettes (`AtelierPalette`)**:
  - **Hermitage Orange** — Obsidian dial with burnt tangerine chapter ring & hands
  - **Étoupe & Rose** — Warm étoupe slate with rose gold accents
  - **Ultra Nightflight** — Deep midnight blue with international orange highlights
  - **Grand Feu Cream** — Enamel cream dial with bridle chestnut & heat-blued seconds hand
- **60 Hz Sweeping Timepiece (`AtelierDialView` + `HorologyEngine`)**:
  - Precision trigonometry hand angles with smooth 60 Hz animation when awake and power-saving 1 Hz Always-On Display mode (`isLuminanceReduced`).
  - 24-hour GMT complication sub-dial (`Europe/Bucharest`, `Europe/London`, `Europe/Paris`), date/weekday complication, battery ring, and custom dial monogram.
- **3 Numeral Geometries (`AtelierNumeralStyle`)**: `2·4·6·8·10·12`, `All 1–12`, and `Minimal Baton`.
- **On-Watch Interactive Controls**:
  - Rotate the **Digital Crown** (with haptic detents) or double-tap the dial to cycle palettes live.
  - Long-press the dial to open the on-watch customization sheet.
- **410×502 Photos Watch Face Exporter (`AtelierWallpaperView`)**:
  - Renders stitched Apple Watch Ultra wallpapers with upper headroom reserved for watchOS's native top-aligned Photos clock.
  - Saves directly to the iPhone Photos library (`NSPhotoLibraryAddUsageDescription`).

---

## Project Structure

```text
├── project.yml                  # XcodeGen specification (iOS + watchOS targets)
└── Sources/
    ├── Shared/
    │   ├── HorologyEngine.swift             # Palettes, numeral styles, GMT & trig calculations
    │   ├── AtelierDialView.swift            # Live 60Hz SwiftUI watch face renderer
    │   ├── AtelierWallpaperView.swift       # 410×502 Photos Watch Face wallpaper renderer
    │   └── AtelierConnectivityBridge.swift  # WatchConnectivity + UserDefaults sync
    ├── iOS/
    │   ├── AtelierCompanionApp.swift
    │   └── CompanionStudioView.swift        # Live Ultra preview bezel, controls & Photos exporter
    └── Watch/
        ├── AtelierWatchApp.swift
        └── WatchFaceContentView.swift       # Digital Crown & Always-On watchOS host view
```

---

## Getting Started

1. Generate the Xcode project (optional, if you modify `project.yml`):
   ```bash
   xcodegen generate
   ```
2. Open `MaisonMihaela.xcodeproj` in Xcode.
3. Update `DEVELOPMENT_TEAM` and bundle identifiers under **Signing & Capabilities** for your own Apple Developer team when deploying to a physical iPhone & Apple Watch.
4. Build and run the **MaisonMihaela** scheme on your paired iPhone (which embeds **MaisonMihaelaWatch** for your Apple Watch).

---

## License

MIT License — Copyright (c) 2026 BitForge Labs
