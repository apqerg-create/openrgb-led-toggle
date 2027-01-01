# leds.ps1 - turn all PC LEDs on/off via OpenRGB
# Usage: powershell -ExecutionPolicy Bypass -File leds.ps1 -State Off
#        powershell -ExecutionPolicy Bypass -File leds.ps1 -State On
# Run as Administrator (OpenRGB needs it for RAM / some motherboard controllers).
param(
  [Parameter(Mandatory=$true)][ValidateSet("On","Off")][string]$State,
  [string]$OpenRGBPath,
  [string]$ProfileDir = "$env:APPDATA\OpenRGB"
)

$ErrorActionPreference = "Continue"
if ($OpenRGBPath) {
  if (-not (Test-Path -LiteralPath $OpenRGBPath -PathType Leaf)) {
    Write-Error "OpenRGB not found at the path given to -OpenRGBPath."
    exit 1
  }
  $exe = $OpenRGBPath
} else {
  $candidates = @(
    "$env:ProgramFiles\OpenRGB\OpenRGB.exe",
    "${env:ProgramFiles(x86)}\OpenRGB\OpenRGB.exe",
    "$env:LOCALAPPDATA\Programs\OpenRGB\OpenRGB.exe"
  )
  $exe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $exe) {
    $cmd = Get-Command OpenRGB.exe -ErrorAction SilentlyContinue
    if ($cmd) { $exe = $cmd.Source }
  }
}
if (-not $exe) { Write-Error "OpenRGB not found. Install OpenRGB first."; exit 1 }

$fileName = $State.ToLower() + ".orp"
$profile = Join-Path $ProfileDir $fileName
if (-not (Test-Path -LiteralPath $profile) -and -not $PSBoundParameters.ContainsKey("ProfileDir")) {
  # OpenRGB saves its profiles in the profiles subfolder of its config folder.
  $standardProfile = Join-Path (Join-Path $ProfileDir "profiles") $fileName
  if (Test-Path -LiteralPath $standardProfile) { $profile = $standardProfile }
}

if (Test-Path -LiteralPath $profile) {
  # Preferred path: restore the exact saved look (on.orp) or all-off (off.orp)
  & $exe --profile $profile | Out-Null
  Write-Host "LEDs $State (profile $profile)"
  exit 0
}

# Fallback before profiles are saved: hit every device index directly.
# Devices without an Off mode get Static black, which is effectively off.
for ($i = 0; $i -lt 16; $i++) {
  if ($State -eq "Off") {
    & $exe --device $i --mode Off 2>$null | Out-Null
    & $exe --device $i --mode Static --color 000000 2>$null | Out-Null
  } else {
    & $exe --device $i --mode Static --color FFFFFF 2>$null | Out-Null
  }
}
Write-Host "LEDs $State (direct mode; save on.orp/off.orp profiles for the exact look)"
