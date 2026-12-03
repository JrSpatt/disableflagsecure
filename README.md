# DisableFlagSecure

An Android root module that patches the device's `services.jar` to disable `FLAG_SECURE` restrictions.

## Features

- Patches the installed framework during module installation.
- Supports ARM and ARM64 devices.
- Includes an optional MIUI/HyperOS patch selection during installation.
- Verifies the patched DEX files and confirms that the required method was found before completing installation.

## Requirements

- Android 12 (API 31) or later.
- Magisk 26 or later.
- A supported ARM or ARM64 device.
- A ROM whose framework matches one of the patch rules included in the module.

Compatibility can vary by device, Android version, and ROM.

## Installation

1. Download the module ZIP from the project's [Releases](../../releases) page.
2. In Magisk, open **Modules** and select the downloaded ZIP.
3. If the installer detects MIUI or HyperOS, follow the on-screen prompt to enable or skip the optional patch.
4. Reboot the device after installation.

To remove the module, uninstall it from Magisk and reboot.

## Building the module ZIP

The repository contains the module files under [`module/`](module/). From the repository root, create a ZIP containing the contents of that directory, preserving file paths and executable permissions.

The prebuilt installation package is included under [`downloads/`](downloads/).

## Troubleshooting

- If installation reports that no supported method was found, the device's framework may not match the included rules.
- If installation fails while an earlier version is active, disable the module and reboot before installing again.
- If the behavior does not change after reboot, check that the module is enabled and review the installation output.

## Project structure

| Path | Description |
| --- | --- |
| [`module/`](module/) | Module metadata, installer, patch rules, and bundled tools |
| [`module/META-INF/src/`](module/META-INF/src/) | Source code for the JAR packaging utility |
| [`downloads/`](downloads/) | Prebuilt installation ZIP |

## License

Project code is distributed under [GPL-3.0-only](LICENSE). Third-party components retain their respective licenses. See [`licenses/`](licenses/) for available notices.
