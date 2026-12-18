# FPS Doctor v0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A read-only PowerShell tool that scans a gaming PC and prints a bilingual report of what limits FPS.

**Architecture:** `Get-FpsSystemInfo` collects everything once into a `$Sys` object; each check is a pure function `Test-FpsCheck<Name> -Sys $Sys` returning findings; the renderer prints the console report and a Markdown file. `build.ps1` concatenates `src/` into one `dist/fps-doctor.ps1`.

**Tech Stack:** Windows PowerShell 5.1 (+ PowerShell 7), CIM, registry reads, `powercfg`, user32 P/Invoke via `Add-Type`. Tests: a dependency-free runner `tests/run.ps1` (no Pester — works identically on every machine and CI).

**Spec:** `docs/superpowers/specs/2026-12-18-fps-doctor-design.md`

## Global Constraints

- Never writes to the registry/system, never needs admin, no network.
- All `.ps1` files saved as UTF-8 **with BOM** (PS 5.1 misreads Cyrillic otherwise); enforced by a test.
- Console uses ASCII markers `[X] [!] [i] [OK]` with colours (emoji break in the legacy console); the Markdown file uses 🔴🟡🔵🟢.
- One broken check must never break the report (try/catch → Info finding `check.failed`).
- When unsure: Warn/Info, never Bad.

## Review Focus

1. Missing data (CIM blocked, VM, no `powercfg`) → checks return nothing, no exceptions. Test: every check with an all-`$null` `$Sys`.
2. iGPU + dGPU laptops → primary GPU is the discrete one. Test in collector helper `Select-FpsPrimaryGpu`.
3. Non-English Windows → power plan detected by GUID, not name. Test `Get-FpsPowerPlanKind`.
4. 4 GB+ VRAM reported as 4 GB by WMI (uint32 cap) → VRAM read from registry `qwMemorySize`.
5. `irm | iex` with BOM-prefixed text → dist runs. Test in build verification.

---

### Task 1: Core — i18n, finding model, test runner
**Files:** `src/Core/I18n.ps1`, `src/Core/Finding.ps1`, `src/Strings/en.ps1`, `src/Strings/ru.ps1`, `src/load.ps1`, `tests/run.ps1`, `tests/Core.Tests.ps1`
**Produces:** `Get-FpsText -Key <string> [-FormatArgs <object[]>] -> string` (fallback en → key); `Resolve-FpsLanguage <auto|en|ru> -> 'en'|'ru'`; `New-FpsFinding -Id -Severity <Bad|Warn|Info|Ok> -Key -FormatArgs -Weight -Tip`; title text = `<Key>.title`, fix = `<Key>.fix` (optional).
- [ ] Tests: en/ru have identical key sets; missing key returns key; `-f` formatting; ru UI culture → 'ru', `de` → 'en'; all `.ps1` start with BOM.
- [ ] Implement, run `powershell -File tests/run.ps1`, commit.

### Task 2: Collector
**Files:** `src/Core/Collect.ps1`, `tests/Collect.Tests.ps1`
**Produces:** `Get-FpsSystemInfo -> [pscustomobject]` with `Now, Os{Caption,Build}, Cpu{Name,Cores,Threads}, Gpus[]{Name,Vendor,VramGB,DriverVersion,DriverDate,IsIntegrated,IsVirtual}, PrimaryGpu, RamGB, RamSticks, SystemDrive{Letter,SizeGB,FreeGB,MediaType SSD|HDD|Unknown}, PowerPlan{Guid,Name}, GameMode bool?, Hags bool?, StartupCount int?, Displays[]{Name,Width,Height,CurrentHz,MaxHz}`; any section may be `$null`.
Helpers: `Get-FpsGpuVendor <name>`, `Test-FpsIntegratedGpu <name> <vendor>`, `Select-FpsPrimaryGpu <gpus>`, `Get-FpsPowerPlanKind <plan> -> Saver|Balanced|High|Unknown` (GUIDs: saver a1841308-3541-4fab-bc81-f71556f20b4a, balanced 381b4222-f694-41f0-9685-ff5bb260df2e, high 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c, ultimate e9a42b02-d5df-448d-aa00-03f14749eb61; else name regex Ryzen/High/Ultimate/Высок/Максим → High).
- [ ] Tests for helpers (RX 570 discrete, "AMD Radeon(TM) Graphics" integrated, Intel UHD integrated, Arc discrete, dGPU preferred over iGPU, virtual adapter ignored, plan GUIDs). Live smoke: `Get-FpsSystemInfo` returns object without throwing.
- [ ] Implement, run, commit.

### Task 3: Checks
**Files:** `src/Checks/*.ps1` (one per check), `src/Core/Tiers.ps1`, `tests/Checks.Tests.ps1`
**Consumes:** `$Sys`, `New-FpsFinding`. **Produces:** functions `Test-FpsCheck*` discovered by name.
Thresholds/weights: driver >365 d Warn 50; power Saver Bad 70, Balanced Warn 15; GameMode off Warn 25; HAGS Info; RAM <8 Bad 90, <16 Warn 40, 1 stick Warn 55; disk free <5% Bad 60, <10% Warn 30; system on HDD Warn 35; VRAM ≤2 Bad 70, ≤4 Warn 30; startup >12 Warn 20; display MaxHz > CurrentHz+2 Warn 80; only iGPU Warn 85; bottleneck CPU tier < GPU tier −1 Warn 75, GPU tier < CPU tier −1 Warn 45, else Ok; upscaling Info (DLSS for RTX, XeSS for Arc, FSR+RSR for AMD, FSR otherwise).
`Get-FpsCpuTier <name> -> 1..5|$null`, `Get-FpsGpuTier <name> -> 0..5|$null` (ordered regex table).
- [ ] Tests: each threshold boundary on both sides; Ryzen 5 1500X→2, RX 570→2 → balanced; all checks silent on null `$Sys`.
- [ ] Implement, run, commit.

### Task 4: Report, entry point, build
**Files:** `src/Core/Report.ps1`, `src/Main.ps1`, `build.ps1`, `tests/Report.Tests.ps1`
**Produces:** `Invoke-FpsChecks -Sys -> findings[]`, `Get-FpsHeadline <findings>`, `Write-FpsConsoleReport`, `ConvertTo-FpsMarkdown -Sys -Findings -> string`, `Invoke-FpsDoctor [-Lang auto|en|ru] [-OutFile path] [-NoSave]`; `build.ps1` → `dist/fps-doctor.ps1` (UTF-8 BOM, parses clean, ends with `Invoke-FpsDoctor @args`).
- [ ] Tests: throwing check → `check.failed` Info; headline = max-weight Bad/Warn; no Bad/Warn → `main.allgood`; markdown contains repo link and severities in order Bad, Warn, Info, Ok.
- [ ] Build; run dist via `-File` and via `iex` of BOM-prefixed text; commit.

### Task 5: Repo polish
**Files:** `README.md` (en), `README.ru.md`, `docs/TIPS.md` (anchors = finding Tip ids), `LICENSE` (MIT), `.editorconfig`, `.gitattributes`, `.github/workflows/test.yml` (windows-latest: tests on powershell + pwsh, build).
- [ ] Write, commit.
