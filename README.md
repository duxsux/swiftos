# SwiftOS
Lightweight Linux for low-spec 64-bit PCs: custom-built 7.0 kernel, Ubuntu 26.04 base, Wayfire desktop.

## Build the image
On Ubuntu 24.04 or newer: `sudo bash build.sh` (roughly 1-2 hours). Output: /root/os/SwiftOS-1.0-x86_64.iso
Or put these files in a GitHub repository and run Actions > Build SwiftOS; the ISO appears under Releases.

## Flash
Write the ISO with balenaEtcher, or Rufus (choose "DD image" mode). This erases the stick (4 GB or larger).
Turn Secure Boot OFF. Boot from USB (usually F12, F11 or Esc at power-on).

## Use
Live login is automatic (user `live`, password `live`). Apps > Install SwiftOS puts it on a disk and ERASES that disk.
Super+Space apps, Super+Tab overview, Super+Enter terminal, Super+E workspaces, Alt+Tab switch.
