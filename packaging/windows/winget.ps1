# Writes a release's winget manifests from the templates in winget\,
# with the hash and product code of each MSI, and has winget check them.
#
#   packaging\windows\winget.ps1 -Version 1.8.0 -Packages packages -Out manifests
#
# Packages holds triib-VERSION-x64.msi and triib-VERSION-arm64.msi, the
# very files the release has.
#
# The templates name no Scope: Windows lists triib as machine-wide where an
# elevated user installs it, though it goes in for that user alone, and
# winget offers no upgrade whose Scope differs from the one listed.
param(
    [Parameter(Mandatory)] [string] $Version,
    [Parameter(Mandatory)] [string] $Packages,
    [Parameter(Mandatory)] [string] $Out,
    [string] $Date = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

# A value of an MSI's Property table.
function Get-MsiProperty([string] $Path, [string] $Name) {
    $installer = New-Object -ComObject WindowsInstaller.Installer
    $invoke = [System.Reflection.BindingFlags]::InvokeMethod
    $get = [System.Reflection.BindingFlags]::GetProperty
    $database = $installer.GetType().InvokeMember('OpenDatabase', $invoke, $null, $installer, @($Path, 0))
    $query = "SELECT Value FROM Property WHERE Property = '$Name'"
    $view = $database.GetType().InvokeMember('OpenView', $invoke, $null, $database, @($query))
    [void] $view.GetType().InvokeMember('Execute', $invoke, $null, $view, $null)
    $record = $view.GetType().InvokeMember('Fetch', $invoke, $null, $view, $null)
    if (-not $record) { throw "$Path has no $Name" }
    $record.GetType().InvokeMember('StringData', $get, $null, $record, @(1))
    [void] $view.GetType().InvokeMember('Close', $invoke, $null, $view, $null)
}

$values = @{
    VERSION = $Version
    DATE    = $Date
    URL     = "https://github.com/scrambletools/triib/releases/download/v$Version"
}
foreach ($arch in 'x64', 'arm64') {
    $msi = (Resolve-Path (Join-Path $Packages "triib-$Version-$arch.msi")).Path
    $built = Get-MsiProperty $msi ProductVersion
    if ($built -ne $Version) { throw "$msi is version $built, not $Version" }
    $key = $arch.ToUpper()
    $values["${key}_SHA256"] = (Get-FileHash $msi -Algorithm SHA256).Hash
    $values["${key}_PRODUCT"] = Get-MsiProperty $msi ProductCode
    $values["${key}_UPGRADE"] = Get-MsiProperty $msi UpgradeCode
}

New-Item -ItemType Directory -Force $Out | Out-Null
foreach ($template in Get-ChildItem (Join-Path $here 'winget\*.yaml')) {
    # Git may check the templates out with CRLF.
    $text = [System.IO.File]::ReadAllText($template.FullName).Replace("`r`n", "`n")
    foreach ($name in $values.Keys) { $text = $text.Replace("{$name}", $values[$name]) }
    if ($text -cmatch '\{[A-Z0-9]+(_[A-Z0-9]+)?\}') { throw "$($template.Name) still has $($Matches[0])" }
    $file = Join-Path (Resolve-Path $Out).Path $template.Name
    [System.IO.File]::WriteAllText($file, $text)
    Write-Host "== $($template.Name)`n$text"
}

winget validate --manifest $Out --disable-interactivity
# APPINSTALLER_CLI_ERROR_MANIFEST_VALIDATION_WARNING: valid, with warnings.
# Some versions of winget warn of the schema line even as Microsoft's own
# manifests have it.
if ($LASTEXITCODE -eq -1978335192) { exit 0 }
if ($LASTEXITCODE -ne 0) { throw "winget refuses the manifests" }
