# Rubylight Xbox Mode

Adds Windows' **Xbox mode** (the full screen experience) as an app of a stock
[Rubylight](https://github.com/RamazanKara/Rubylight) host. Launch it from a client and Windows
switches into Xbox mode for the stream; when the stream ends, Windows leaves Xbox mode and puts
your windows back where they were.

The entry is called "Xbox mode" and uses the UUID `7fffffe7-0000-4000-8000-00000000c1e0`, which
[Clue](https://github.com/DanielD2G/Clue) shows as its Xbox launch mode. Any Moonlight-compatible
client sees it as an ordinary app.

## Install

In PowerShell (Windows PowerShell 5.1 or PowerShell 7), as your normal user:

```powershell
irm https://raw.githubusercontent.com/DanielD2G/rubylight-xbox-mode/main/install.ps1 | iex
```

The script downloads the helper of the release it pins, checks the file's SHA-256 against the
value written in the script, and runs `rubylight-xbox-mode.exe install`. Windows asks for an
administrator once, because the helper goes to `Program Files` and Rubylight's app list is
writable only by administrators. If everything is already in place it says so and asks for
nothing. The temporary download is deleted at the end.

Rubylight does not need a restart: it picks up the new app at the next app list or launch.

## Uninstall

```powershell
& "$env:ProgramFiles\Rubylight Xbox Mode\rubylight-xbox-mode.exe" uninstall | Out-Host
```

This removes the Xbox mode entry (only if this tool installed it) and the helper copy, which
disappears a few seconds after the command ends. Your other apps are left alone.

## What it changes on your PC

- **A helper copy** at `%ProgramFiles%\Rubylight Xbox Mode\rubylight-xbox-mode.exe`, in a folder
  of its own, so that updating or uninstalling Rubylight cannot take it away.
- **One entry in Rubylight's app list**: the file named by `file_apps` in
  `%ProgramData%\Butterpollo\config\sunshine.conf`, `apps.json` there by default. The entry runs
  `rubylight-xbox-mode.exe enter` before the stream and `exit` after it, and has
  `terminate-on-pause` set. The rest of the file is kept as it is. Before each change the old
  file is saved under `backups\apps.json.before-rubylight-xbox-mode-<time>` next to it, and the
  new one replaces it in one step.
- **While a stream runs**, a small state file at `%LOCALAPPDATA%\RubylightXboxMode\xbox-mode.json`
  remembers your windows, so that `exit` can put them back.

Nothing else: no service, no driver, no registry, firewall or Windows setting, no scheduled task.
Rubylight is never stopped or restarted.

If an Xbox mode entry already exists:

- one that runs an older copy of this helper (`cluehost-xbox-mode.exe`, `cluelight-xbox-mode.exe`
  or `clue-xbox-mode.exe`, including one whose file is gone) is repaired to run the new copy;
- one that runs anything else, or was changed by hand beyond the helper's single preparation
  command, is left alone and the install stops with an explanation.

If [ClueLight](https://github.com/DanielD2G/ClueLight) is the only host on the PC, the tool
changes nothing: ClueLight publishes its own Xbox mode. Installing or uninstalling while a
stream is in Xbox mode is refused until the stream ends.

## When the client disconnects

Because the entry has `terminate-on-pause`, Rubylight closes it as soon as the last device
leaves, with no grace period. That runs `exit`: Windows leaves Xbox mode and your windows come
back. Reconnecting starts Xbox mode again from the start. If you were already in Xbox mode
before the stream, it stays on afterwards.

If the host crashes in the middle of a stream, `exit` never runs and Windows stays in Xbox mode.
Leave it by hand, or run:

```powershell
& "$env:ProgramFiles\Rubylight Xbox Mode\rubylight-xbox-mode.exe" recover | Out-Host
```

## Requirements

- 64-bit Windows 11 with Xbox mode (the full screen experience). Check with
  `rubylight-xbox-mode.exe status`: `"supported": true` means it is available.
- Stock Rubylight, installed with its setup and started at least once.
- An administrator account to approve the install.

## Commands

```
rubylight-xbox-mode.exe install     Add Xbox mode to stock Rubylight's apps
rubylight-xbox-mode.exe uninstall   Take it out again, with the helper copy
rubylight-xbox-mode.exe status      What Windows says about Xbox mode, as JSON
rubylight-xbox-mode.exe enter       Switch to Xbox mode (Rubylight runs this)
rubylight-xbox-mode.exe exit        Leave Xbox mode, restore the windows (Rubylight runs this)
rubylight-xbox-mode.exe recover     Undo a session whose exit never ran
```

Exit codes: 0 done, 1 install or uninstall failed, 2 bad usage, 3 Xbox mode is not available,
4 Windows refused, 5 timed out.

The program has no console window of its own (Rubylight runs it during streams). From a
terminal, pipe it to `Out-Host` as above so that PowerShell waits for it and shows its output.

## Unsigned

The executable is not code-signed. Windows' administrator prompt shows "Unknown publisher" and
SmartScreen may warn about it. The install script only runs the file whose SHA-256 matches the
value pinned in the script, and every release lists the same hash. To build it yourself:
`cargo build --release` with the Rust toolchain in `rust-toolchain.toml` and the MSVC build
tools.

## Not affiliated

This is an independent project. It is not affiliated with, endorsed by or supported by
Rubylight's author or by Microsoft. Please report problems here, not to Rubylight.

## License

GPL-3.0; see [LICENSE](LICENSE) and [NOTICE](NOTICE). Releases are made as described in
[RELEASE.md](RELEASE.md).
