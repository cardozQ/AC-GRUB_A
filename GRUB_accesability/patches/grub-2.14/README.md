# BIOS Speaker Menu Accessibility — GRUB 2.14

## Overview

This patch introduces BIOS PC Speaker audio feedback for GRUB menu selection changes.

The implementation provides a short audible tone when the selected menu entry changes. It uses GRUB's existing speaker functionality on PC BIOS platforms and keeps architecture-specific speaker operations isolated from generic menu handling.

## Source baseline

| Property | Value |
|---|---|
| Project | Ubuntu GRUB |
| Version | GRUB 2.14 |
| Baseline tag | `debian/2.14-2ubuntu3` |
| Baseline commit | `280dc05a918cb7640583d1b821ce51b70d417b1b` |
| Implementation branch | `feature/bios-speaker-menu-accessibility` |
| Implementation commit | `3159291b02c889fa089b549a03cc231c568b643d` |

## Patch

File: `0001-bios-speaker-menu-accessibility.patch`

SHA-256:

`b1be6436a687de719f7a62ed321ad27c60f41918ec5d7e1478e1d9b6ca3262b2`

## Implementation

The patch modifies four files:

1. `grub-core/Makefile.core.def`
   - Registers the new accessibility source file.

2. `include/grub/normal.h`
   - Declares the menu accessibility lifecycle functions.

3. `grub-core/normal/menu.c`
   - Integrates accessibility notifications into menu initialization, selection changes and menu session lifecycle.

4. `grub-core/normal/menu_accessibility.c`
   - Implements session management and BIOS speaker feedback.

### Current feedback behaviour

| Event | Behaviour |
|---|---|
| Menu selection changes | 800 Hz tone for 60 ms |
| Repeated selection notification | Suppressed when the entry has not changed |
| Nested menu sessions | Session-depth management |
| Menu session cleanup | Speaker is switched off and state is reset |

Speaker-specific operations are guarded by `GRUB_MACHINE_PCBIOS`.

## Applying the patch

Start from a clean checkout of the specified baseline:

```bash
git checkout debian/2.14-2ubuntu3
```

Apply:

```bash
git apply 0001-bios-speaker-menu-accessibility.patch
```

Verify:

```bash
git diff --check
git status --short
```

## Build

The implementation was built using a Debian 12 Docker environment.

Required Autotools dependencies installed during verification:

```bash
apt-get update
apt-get install -y autoconf automake autoconf-archive libtool gawk
```

Configure the BIOS target:

```bash
mkdir -p build-bios
cd build-bios

../configure \
  --target=i386 \
  --with-platform=pc \
  --prefix=/usr \
  --disable-werror
```

Build:

```bash
make -j2 AWK=gawk
```

Verify the accessibility symbols:

```bash
nm grub-core/normal.mod | grep grub_menu_accessibility
```

Expected symbols:

- `grub_menu_accessibility_begin`
- `grub_menu_accessibility_end`
- `grub_menu_accessibility_menu_init`
- `grub_menu_accessibility_selection_changed`

## Runtime verification

The patch was independently applied to a clean GRUB 2.14 baseline, rebuilt and packaged into a BIOS bootable ISO.

QEMU launch:

```bash
qemu-system-i386 \
  -m 512M \
  -cdrom grub-2.14-clean-patch.iso \
  -boot d \
  -audiodev pa,id=grubspk \
  -machine pcspk-audiodev=grubspk
```

Runtime verification confirmed audible selection feedback in the clean patched build.

Nested-menu navigation and return to the parent menu were also tested in the development build.

## Verified clean ISO

Filename: `grub-2.14-clean-patch.iso`

SHA-256:

`5dfe7ed9c70de94aa8a2eb76a5505230384c7ddd14fb30aa6ec01153671ac551`

## Current limitations

- BIOS PC Speaker backend only.
- UEFI audio feedback is not implemented.
- No configurable enable/disable option yet.
- No distinct activation, submenu or error patterns yet.
- No speech feedback implementation.
- Physical hardware testing and accessibility user evaluation remain outstanding.

## Development status

**BIOS selection feedback prototype — v0.1**

The patch is independently reproducible against the specified baseline and has passed clean-build and QEMU runtime verification.

Further development should focus on a maintainable event and pattern architecture, configurable behaviour and broader accessibility testing.
