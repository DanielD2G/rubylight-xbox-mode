# Installs Rubylight Xbox Mode: adds Windows' Xbox mode as an app of a stock Rubylight host.
#
#   irm https://raw.githubusercontent.com/DanielD2G/rubylight-xbox-mode/main/install.ps1 | iex
#
# It downloads the helper of the release pinned below into a new temporary folder, checks the
# file's SHA-256 against the value written here, runs `rubylight-xbox-mode.exe install` (which
# asks Windows for an administrator only when there is something to change), prints its report
# and exit code, and deletes the temporary folder. Nothing it downloaded runs before the check.
#
# Works in Windows PowerShell 5.1 and PowerShell 7. It never calls `exit`, so the window it runs
# in stays open.

& {
    # Updated together at each release (RELEASE.md). An empty hash means nothing was published.
    $Version = '0.1.0'
    $Sha256 = 'f12c69b7d395f42ba492d10e7cf7baa15dd42826c62636be6a25bcb8365d421f'

    $Repository = 'DanielD2G/rubylight-xbox-mode'
    $ExeName = 'rubylight-xbox-mode.exe'

    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    function Write-Failure([string] $Message) {
        Write-Host "Rubylight Xbox Mode: $Message" -ForegroundColor Red
    }

    if ([string]::IsNullOrWhiteSpace($Sha256)) {
        Write-Failure "no release has been published yet, so there is nothing to install. Nothing was changed."
        return
    }
    if (-not [Environment]::Is64BitOperatingSystem) {
        Write-Failure "this needs 64-bit Windows. Nothing was changed."
        return
    }

    # Tests point this at a local copy; the hash above is checked all the same.
    $BaseUrl = $env:RUBYLIGHT_XBOX_MODE_BASE_URL
    if ([string]::IsNullOrWhiteSpace($BaseUrl)) {
        $BaseUrl = "https://github.com/$Repository/releases/download/v$Version"
    }
    $Url = "$($BaseUrl.TrimEnd('/'))/$ExeName"

    $Temp = Join-Path ([IO.Path]::GetTempPath()) ("rubylight-xbox-mode-" + [guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Path $Temp | Out-Null
        $Exe = Join-Path $Temp $ExeName

        Write-Host "Downloading Rubylight Xbox Mode $Version ..."
        try {
            # Windows PowerShell 5.1 may not offer TLS 1.2 by default; GitHub needs it.
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -Uri $Url -OutFile $Exe -UseBasicParsing
        } catch {
            Write-Failure "could not download $Url ($($_.Exception.Message)). Release v$Version may not be published yet. Nothing was changed."
            return
        }

        $Actual = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash
        if ($Actual -ne $Sha256.Trim().ToUpperInvariant()) {
            Remove-Item -LiteralPath $Exe -Force -ErrorAction SilentlyContinue
            Write-Failure "the downloaded file is not the published release (SHA-256 $Actual, expected $($Sha256.ToUpperInvariant())). It was deleted without running. Nothing was changed."
            return
        }

        $Arguments = @('install')
        # Hidden test options of the tool: a scratch app library and install folder.
        if ($env:RUBYLIGHT_XBOX_MODE_APPS_JSON) { $Arguments += @('--apps-json', $env:RUBYLIGHT_XBOX_MODE_APPS_JSON) }
        if ($env:RUBYLIGHT_XBOX_MODE_INSTALL_DIR) { $Arguments += @('--install-dir', $env:RUBYLIGHT_XBOX_MODE_INSTALL_DIR) }

        # The tool has no console of its own: the pipe makes PowerShell wait for it and show its
        # report. Windows asks for an administrator if the tool needs one.
        & $Exe @Arguments | Out-Host
        $Code = $LASTEXITCODE
        if ($Code -eq 0) {
            Write-Host "Rubylight Xbox Mode: done (exit code 0)." -ForegroundColor Green
        } else {
            Write-Failure "install ended with exit code $Code (1 failed, 2 bad usage, 3 Xbox mode is not available)."
        }
    } finally {
        # The tool's administrator run may hold its file for a moment after it ends.
        for ($i = 0; $i -lt 10 -and (Test-Path -LiteralPath $Temp); $i++) {
            Remove-Item -LiteralPath $Temp -Recurse -Force -ErrorAction SilentlyContinue
            if (Test-Path -LiteralPath $Temp) { Start-Sleep -Milliseconds 500 }
        }
    }
}
