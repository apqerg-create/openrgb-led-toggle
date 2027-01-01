# openrgb-led-toggle

Turns all PC LEDs on or off using [OpenRGB](https://openrgb.org/).

## Requirements

- Windows PowerShell
- [OpenRGB](https://openrgb.org/), installed in Program Files, Program Files (x86), or `%LOCALAPPDATA%\Programs\OpenRGB`, or available on PATH
- Run as Administrator (OpenRGB needs this for RAM and some motherboard controllers)

## Usage

```powershell
powershell -ExecutionPolicy Bypass -File .\leds.ps1 -State Off
powershell -ExecutionPolicy Bypass -File .\leds.ps1 -State On
```

Optional parameters:

- `-OpenRGBPath`: path to `OpenRGB.exe`, if it is installed elsewhere.
- `-ProfileDir`: folder containing saved profiles. Defaults to `%APPDATA%\OpenRGB`, OpenRGB's standard config folder.

```powershell
.\leds.ps1 -State On -OpenRGBPath $openRgbExe -ProfileDir $profileFolder
```

If the profile folder contains `on.orp` or `off.orp` for the requested state, the script applies that saved OpenRGB profile. With the default folder, it also checks the `profiles` subfolder, where OpenRGB saves profiles. Otherwise it sets devices 0–15 to off (falling back to static black) or to static white.

## License

[MIT](LICENSE)
