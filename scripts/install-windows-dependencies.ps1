$ErrorActionPreference = "Stop"

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget is required but was not found on PATH. Install or update App Installer from the Microsoft Store, then run this script again."
}

$Packages = @(
    @{ Id = "JohnMacFarlane.Pandoc"; Command = "pandoc" },
    @{ Id = "Tectonic.Tectonic"; Command = "tectonic" }
)

foreach ($Package in $Packages) {
    if (-not (Get-Command $Package.Command -ErrorAction SilentlyContinue)) {
        Write-Host "Installing $($Package.Command) with winget..."
        & winget install --id $Package.Id --exact --source winget --accept-source-agreements --accept-package-agreements
        $WingetExitCode = $LASTEXITCODE

        if (Get-Command $Package.Command -ErrorAction SilentlyContinue) {
            Write-Host "$($Package.Command) is available; continuing."
        } elseif ($Package.Command -eq "tectonic") {
            Write-Warning "winget could not install Tectonic (exit code $WingetExitCode). Falling back to the official Tectonic PowerShell installer."

            $InstallDirectory = Join-Path $env:LOCALAPPDATA "Programs\Tectonic"
            New-Item -ItemType Directory -Path $InstallDirectory -Force | Out-Null
            $InstallerScript = (New-Object System.Net.WebClient).DownloadString("https://drop-ps1.fullyjustified.net")
            Push-Location $InstallDirectory
            try {
                Invoke-Expression $InstallerScript
            } finally {
                Pop-Location
            }

            $InstalledTectonic = Join-Path $InstallDirectory "tectonic.exe"
            if (-not (Test-Path $InstalledTectonic)) {
                throw "The official Tectonic installer completed but tectonic.exe was not found in $InstallDirectory."
            }

            $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
            $PathEntries = @($UserPath -split ";" | Where-Object { $_ })
            if ($InstallDirectory -notin $PathEntries) {
                $UpdatedUserPath = (@($PathEntries) + $InstallDirectory) -join ";"
                [Environment]::SetEnvironmentVariable("Path", $UpdatedUserPath, "User")
            }
            $env:Path = "$InstallDirectory;$env:Path"
        } else {
            throw "winget could not make $($Package.Command) available (exit code $WingetExitCode). Confirm it is installed and available on PATH, then run the installer again."
        }
    }
}

$UserFontDirectory = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
$FontDirectory = if (Test-Path $UserFontDirectory) { $UserFontDirectory } else { Join-Path $env:WINDIR "Fonts" }
$FontFiles = @(
    @{ Source = "UbuntuNerdFontPropo-Regular.ttf"; Destination = "UbuntuNerdFontPropo-Regular.ttf" },
    @{ Source = "UbuntuNerdFontPropo-Bold.ttf"; Destination = "UbuntuNerdFontPropo-Bold.ttf" }
)

foreach ($Font in $FontFiles) {
    $FontSource = Join-Path (Join-Path $PSScriptRoot "..\fonts") $Font.Source
    $FontDestination = Join-Path $FontDirectory $Font.Destination
    if (-not (Test-Path $FontDestination)) {
        Copy-Item -LiteralPath $FontSource -Destination $FontDestination
        Write-Host "Installed font: $($Font.Destination)"
    }
}

if (-not (Get-Command pandoc -ErrorAction SilentlyContinue) -or -not (Get-Command tectonic -ErrorAction SilentlyContinue)) {
    throw "Dependencies were installed, but are not yet available on PATH. Open a new terminal and run the installer again."
}

Write-Host "Pandoc, Tectonic, and bundled Ubuntu Nerd Font files are available."
