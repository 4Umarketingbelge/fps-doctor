<div align="center">

# 🩺 FPS Doctor

**Why is my FPS low?** One command, 5 seconds, a plain-language answer.

A read-only check of your Windows gaming PC: it finds what holds your FPS back and tells you exactly what to do.

[Русская версия](README.ru.md) · [Tips explained](docs/TIPS.md)

![tests](https://github.com/4Umarketingbelge/fps-doctor/actions/workflows/test.yml/badge.svg)
![PowerShell 5.1+](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![license MIT](https://img.shields.io/badge/license-MIT-green)

</div>

```
  FPS Doctor 0.1.0  Why is my FPS low? A quick, read-only check of your gaming PC.
  ----------------------------------------------------------------
  Your PC: AMD Ryzen 5 1500X | Radeon RX 570 Series | 4 GB VRAM | 16 GB RAM
  ----------------------------------------------------------------

  [!]  Monitor runs at 60 Hz but supports 144 Hz
        -> Settings > System > Display > Advanced display > choose 144 Hz.
  [!]  Graphics card has 4 GB of video memory
        -> In new games set Textures to Medium.
  [i]  Use AMD FSR for free FPS
        -> Turn on FSR (Quality) in game settings.
  [OK] Processor and graphics card are well matched
  [OK] 16 GB of RAM in 2 sticks
  [OK] Graphics driver is recent (2026-11-30)

  ----------------------------------------------------------------
  Main takeaway: Monitor runs at 60 Hz but supports 144 Hz
  ----------------------------------------------------------------
```

## Run it

Open **PowerShell** (Win + X → Terminal / PowerShell) and paste:

```powershell
irm https://raw.githubusercontent.com/4Umarketingbelge/fps-doctor/main/dist/fps-doctor.ps1 | iex
```

No install, no admin rights. A Markdown report is saved to your Desktop (`fps-doctor-report.md`) so you can paste it on a forum or Discord when asking for help.

Prefer to read before running? Download [`dist/fps-doctor.ps1`](dist/fps-doctor.ps1), look through it, then:

```powershell
powershell -ExecutionPolicy Bypass -File .\fps-doctor.ps1            # auto language
powershell -ExecutionPolicy Bypass -File .\fps-doctor.ps1 -Lang ru   # Russian
powershell -ExecutionPolicy Bypass -File .\fps-doctor.ps1 -NoSave    # don't write the report file
```

## Is it safe?

- **Read-only.** It never writes to the registry, changes settings, installs drivers or overclocks anything.
- **Offline.** It sends nothing anywhere. No telemetry.
- **Readable.** Plain PowerShell, no obfuscation, no downloaded binaries. The source in [`src/`](src) is split into small files.

## What it checks

| Check | What you get |
|---|---|
| CPU ↔ GPU balance | Whether your processor holds back your graphics card (so a GPU overclock is pointless) or the other way round |
| Monitor refresh rate | Catches the classic "144 Hz monitor running at 60 Hz" |
| Graphics driver age | Old driver → where to get a new one |
| Video memory | Texture settings that won't stutter on 2–4 GB cards |
| RAM size & channels | Single-stick (single-channel) RAM costs 10–20% FPS |
| Integrated graphics | Realistic settings when there's no discrete GPU |
| Upscaling | DLSS / FSR / XeSS, whichever your card supports |
| Power plan | Power saver / Balanced / High performance |
| Game Mode, GPU scheduling | Windows gaming settings |
| System drive | Almost-full drive, Windows on an HDD |
| Startup apps | Too many programs eating RAM in the background |

Every finding links to a short explanation in [docs/TIPS.md](docs/TIPS.md).

## Contributing

New checks are welcome, and they are small: one file in `src/Checks/`, one function that reads `$Sys` and returns findings, two strings (English + Russian), one test.

```powershell
powershell -File tests/run.ps1   # tests, no dependencies
powershell -File build.ps1       # rebuild dist/fps-doctor.ps1
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the exact shape of a check.

Translations are wanted too: copy `src/Strings/en.ps1` to your language code.

## License

[MIT](LICENSE)
