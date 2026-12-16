# BIOS Speaker Accessibility — QEMU Test Report

## 1. Test objective

Verify that the GRUB BIOS PC Speaker accessibility implementation builds correctly, integrates into the `normal` module and provides audible feedback during menu navigation.

## 2. Test environment

| Property | Value |
|---|---|
| GRUB version | 2.14 |
| Baseline | `debian/2.14-2ubuntu3` |
| Platform | i386 PC BIOS |
| Build environment | Debian 12 Docker |
| Runtime environment | QEMU |
| Audio backend | PulseAudio |
| Build target | `i386-pc` |

## 3. Build verification

The patch was applied to a separate clean baseline worktree.

Results:

- Patch application: PASS
- `git diff --check`: PASS
- BIOS configuration: PASS
- Compilation: PASS
- Accessibility object symbols: PASS
- Accessibility symbols linked into `normal.mod`: PASS

All four expected accessibility lifecycle symbols were found in the generated `normal.mod`.

## 4. Runtime test cases

| Test | Description | Result |
|---|---|---|
| RT-01 | Boot clean patched GRUB ISO | PASS |
| RT-02 | Navigate between menu entries | PASS |
| RT-03 | Confirm audible selection feedback | PASS |
| RT-04 | Navigate repeatedly in the development build | PASS |
| RT-05 | Enter nested submenu | PASS |
| RT-06 | Navigate inside nested submenu | PASS |
| RT-07 | Return to parent menu | PASS |
| RT-08 | Continue navigation in parent menu | PASS |
| RT-09 | Menu session cleanup | PASS |

Note: Nested-menu and cleanup tests were confirmed in the development build. The clean-baseline runtime test independently confirmed audible selection feedback.

## 5. Verified artifacts

### Implementation commit

`3159291b02c889fa089b549a03cc231c568b643d`

### Patch checksum

`b1be6436a687de719f7a62ed321ad27c60f41918ec5d7e1478e1d9b6ca3262b2`

### Clean ISO checksum

`5dfe7ed9c70de94aa8a2eb76a5505230384c7ddd14fb30aa6ec01153671ac551`

## 6. Test conclusion

The BIOS selection-feedback implementation successfully builds from a clean GRUB 2.14 baseline and provides audible menu selection feedback in QEMU.

Nested-menu navigation and session cleanup were also verified in the development build.

The current result establishes a working BIOS accessibility prototype. It does not yet establish physical hardware compatibility, UEFI support or usability with visually impaired participants.

## 7. Outstanding tests

- Physical BIOS hardware verification.
- Rapid keyboard navigation and feedback timing evaluation.
- Boot timeout and automatic selection behaviour.
- Configurable accessibility enable/disable behaviour.
- Additional event patterns.
- Accessibility recognition testing with visually impaired users.
