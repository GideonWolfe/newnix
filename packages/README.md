`packages` contains lists of packages that are grouped by category. These lists can be imported by a host directly, or by a role/profile.

Custom derivations live in `custom/` and are included from the relevant category.
The gaming list includes `amethyst-mod-manager-unfree` from the pinned
`nixpkgs-unstable` input, with unfree packages enabled for that import.
Its local override adds SQLite to the native Rust extension's build inputs
to fix the upstream `cannot find -lsqlite3` linker failure.
The geography list includes Terrascope (`terrascope`), a terminal world map with
live data layers. It downloads map data into the user's cache on first use;
live weather, aircraft, and earthquake layers require network access.
The radio list includes Termtastic (`termtastic`), a Meshtastic terminal client
with TCP, Bluetooth LE, and serial connections. Its custom derivation uses
`nixpkgs-unstable` because upstream requires Rust 1.95 or newer.
The radio list also includes [FPV-PitScope](https://github.com/Pwn3dP4nd4/FPV-PitScope)
(`FPV-PitScope`), an analog FPV receiver and channel analyzer built from source
with USB radio support and FFmpeg recording. Its udev rules are enabled by the
radio module, granting the active local user access without running as root.
After rebuilding, reconnect a supported RTL8812BU adapter, preferably using
USB 3, and launch it from the application menu or with `FPV-PitScope`.