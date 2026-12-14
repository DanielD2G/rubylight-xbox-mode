# Release checklist

`install.ps1` downloads the release it pins and refuses any file whose SHA-256 differs from the
hash written in it. The hash lives in the script, not next to the exe, so a changed release
asset cannot pass the check. Each release therefore needs one small change to `install.ps1` on
`main`, made through a pull request. No workflow pushes to `main`.

1. **Version.** On a branch, set `version` in `Cargo.toml` to the new `X.Y.Z` and run
   `cargo build` so `Cargo.lock` follows. Merge it to `main` through a pull request with green CI.
2. **Draft.** In Actions, run **Draft release** on `main` with version `X.Y.Z`. It runs the
   tests, builds the exe and creates a **draft** release `vX.Y.Z` with
   `rubylight-xbox-mode.exe` and `rubylight-xbox-mode.exe.sha256`. A draft has no tag yet and is
   not visible to the install script. The run's summary shows the two lines to pin.
3. **Check.** Download the draft's exe, compare `Get-FileHash -Algorithm SHA256` with the
   `.sha256` file and the run summary, and try it on a test PC if you can.
4. **Pin.** On a branch, set in `install.ps1`:

   ```powershell
   $Version = 'X.Y.Z'
   $Sha256 = '<hash from the run summary>'
   ```

   Open a pull request and wait for CI. Do not merge yet.
5. **Publish.** Publish the draft on GitHub (this creates the tag `vX.Y.Z` at the commit it was
   built from), then merge the pull request. Until both are done the one-line install either
   keeps installing the previous release or stops with "could not download"; it never runs an
   unchecked file.
6. **Verify.** On a PC with stock Rubylight, run the one-line install from the README and check
   its report and exit code.

If a release asset is ever replaced, its hash changes and every install refuses it until
`install.ps1` pins the new hash again.
