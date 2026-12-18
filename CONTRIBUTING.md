# Contributing

Thanks for helping! The rules are few:

1. **Read-only.** A check must never change the system, need admin rights or use the network.
2. **No false alarms.** When unsure, use `Warn` or `Info`, not `Bad`. A wrong red mark costs more trust than a missed tip.
3. **Every `.ps1` file is UTF-8 with BOM** (Windows PowerShell 5.1 misreads Cyrillic otherwise). `.editorconfig` sets this; a test enforces it.

## Adding a check

1. If you need new data, add it to `Get-FpsSystemInfo` in `src/Core/Collect.ps1`. Wrap it in `Invoke-FpsSafe` so failures become `$null`.
2. Create `src/Checks/YourThing.ps1`:

```powershell
function Test-FpsCheckYourThing {
    param($Sys)
    if ($null -eq $Sys.YourThing) { return }          # unknown data -> say nothing
    if ($Sys.YourThing -gt 10) {
        New-FpsFinding -Id 'yourthing' -Severity Warn -Key 'yourthing.bad' -FormatArgs $Sys.YourThing -Weight 30 -Tip 'yourthing'
    }
}
```

   Functions named `Test-FpsCheck*` are picked up automatically.
   `Weight` decides what becomes the "Main takeaway" (highest Bad/Warn weight wins).

3. Add `yourthing.bad.title` (and optionally `.fix`) to **both** `src/Strings/en.ps1` and `src/Strings/ru.ps1`. `{0}`, `{1}`… are your `FormatArgs`.
4. Add a section with `<a id="yourthing"></a>` to `docs/TIPS.md`.
5. Add a test to `tests/Checks.Tests.ps1` (use `New-TestSys @{ YourThing = 11 }`), run `powershell -File tests/run.ps1`.
6. Run `powershell -File build.ps1` and commit `dist/fps-doctor.ps1` too.

## Adding a language

Copy `src/Strings/en.ps1` to `src/Strings/<code>.ps1`, change the first line to `$script:FpsStrings['<code>']`, translate, and add the code to `Resolve-FpsLanguage` and to the `-Lang` list in `src/Main.ps1`. The test suite checks that all keys are present.
