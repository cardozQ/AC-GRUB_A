# AC-GRUB — BIOS Speaker Accessibility for GRUB

**Making bootloader navigation more accessible through BIOS PC Speaker audio feedback.**

AC-GRUB is an accessibility-focused development project exploring audio feedback mechanisms for the GNU GRUB bootloader. The goal is to help visually impaired users navigate boot menus independently through distinguishable audio cues.

The current prototype uses the BIOS PC Speaker to provide audible feedback when the selected GRUB menu entry changes.

> **Development status:** Working BIOS selection-feedback prototype (GRUB 2.14). Not yet a complete accessibility solution.

---

## 1. Motivation

Traditional GRUB menu navigation relies primarily on visual information. This creates a barrier for users who cannot see the highlighted menu entry.

The project investigates whether the existing BIOS PC Speaker mechanism can provide useful, low-level audio feedback without introducing heavyweight audio dependencies into the bootloader.

Our initial approach is to build a small, maintainable event-based feedback mechanism integrated into GRUB's existing menu architecture.

## 2. Current Implementation

The active implementation targets Ubuntu GRUB 2.14.

| Component | Current implementation |
|---|---|
| Boot platform | PC BIOS |
| Audio backend | BIOS PC Speaker |
| Feedback event | Menu selection change |
| Tone frequency | 800 Hz |
| Tone duration | 60 ms |
| Duplicate suppression | Implemented |
| Nested menu lifecycle | Session-depth management |
| Architecture guard | `GRUB_MACHINE_PCBIOS` |

### How it works

1. GRUB enters a menu session.
2. The accessibility component initializes its session state.
3. GRUB detects a menu selection change.
4. The accessibility component checks whether the selected entry has changed.
5. On a new selection, the BIOS PC Speaker produces a short tone.
6. When the menu session ends, speaker state and accessibility state are cleaned up.

The implementation keeps generic menu handling separate from BIOS-specific speaker operations.

## 3. Implementation Architecture

```mermaid
flowchart TD
    A["GRUB Menu Navigation"] --> B["Menu Selection Change"]
    B --> C["Accessibility Event Handler"]
    C --> D{"Selection Changed?"}
    D -->|No| E["Suppress Duplicate"]
    D -->|Yes| F["BIOS Speaker Backend"]
    F --> G["800 Hz / 60 ms Tone"]
    H["Menu Session Lifecycle"] --> I["Session Depth Management"]
    I --> J["Speaker Cleanup"]
```

The architecture currently uses four lifecycle functions:

- `grub_menu_accessibility_begin()`
- `grub_menu_accessibility_menu_init()`
- `grub_menu_accessibility_selection_changed()`
- `grub_menu_accessibility_end()`

## 4. Repository Structure

```text
AC_res/
├── README.md
├── .gitmodules
├── .gitignore
├── run-ac.sh
│
└── GRUB_accesability/
    ├── baseline/
    │   └── old/
    │
    ├── docs/
    │   ├── design/
    │   ├── implementation/
    │   ├── testing/
    │   └── historical/
    │
    ├── development/
    │   ├── Dockerfile
    │   └── iso-patch/
    │
    ├── patches/
    │   ├── grub-2.14/
    │   └── 0001-normal-add-bios-menu-selection-audio.patch
    │
    ├── grub-ubuntu/
    └── grub-upstream/
```

## 5. Source Baseline

The active implementation is maintained against Ubuntu GRUB 2.14.

| Property | Value |
|---|---|
| Source | Ubuntu GRUB |
| Version | 2.14 |
| Baseline tag | `debian/2.14-2ubuntu3` |
| Baseline commit | `280dc05a918cb7640583d1b821ce51b70d417b1b` |
| Implementation branch | `feature/bios-speaker-menu-accessibility` |
| Implementation commit | `3159291b02c889fa089b549a03cc231c568b643d` |

The original GRUB 2.06-2ubuntu7.2 source archives are retained for historical research and baseline comparison.

## 6. Build and Testing

The implementation has been built using a Debian 12 Docker environment.

### Build environment

- Debian 12
- GRUB build dependencies
- Autotools
- GCC and associated build tools
- `gawk`

### Build verification

The following have been verified:

- Patch application against a clean GRUB 2.14 baseline.
- BIOS i386 configuration.
- Compilation of GRUB.
- Accessibility symbols linked into `normal.mod`.
- Bootable BIOS ISO generation.

### Runtime verification

QEMU was used to verify the BIOS PC Speaker feedback.

Verified behaviours include:

- Menu selection changes produce audible feedback.
- Repeated notifications for the same entry are suppressed.
- Nested menu navigation produces feedback.
- Returning to the parent menu preserves feedback.
- Menu session cleanup switches off the speaker.

See the [BIOS QEMU Test Report](GRUB_accesability/docs/testing/BIOS-QEMU-REPORT.md) for the test evidence and results.

### Reproduce the implementation

Start with the [GRUB 2.14 patch documentation](GRUB_accesability/patches/grub-2.14/README.md).

It contains the baseline information, patch application instructions, build commands, symbol verification and QEMU runtime instructions.

## 7. Documentation

| Document | Description |
|---|---|
| [Technical Design v0.1](GRUB_accesability/docs/design/Technical_design_v0.1.md) | Architecture, requirements and design decisions |
| [GRUB 2.14 Implementation](GRUB_accesability/docs/implementation/GRUB-2.14-implementation.md) | Implementation details and current status |
| [BIOS QEMU Test Report](GRUB_accesability/docs/testing/BIOS-QEMU-REPORT.md) | Build and runtime verification |
| [Historical GRUB 2.06 POC](GRUB_accesability/docs/historical/GRUB-2.06-POC.md) | Initial prototype and development history |
| [GRUB 2.14 Patch README](GRUB_accesability/patches/grub-2.14/README.md) | Patch application and build instructions |

## 8. Current Limitations

The current implementation is an early-stage prototype.

The following work remains outstanding:

- Configurable accessibility enable/disable option.
- Distinct feedback patterns for menu activation and other interactions.
- Submenu and error feedback patterns.
- UEFI audio support.
- Physical BIOS hardware testing.
- Feedback timing and rapid-navigation evaluation.
- Testing with visually impaired users.
- Further investigation of speech feedback.

The current prototype should not be considered a complete or universally compatible accessibility solution.

## 9. Development Roadmap

| Milestone | Objective | Status |
|---|---|---|
| GRUB 2.06 POC | Demonstrate BIOS speaker feedback | Completed |
| GRUB 2.14 port | Port and verify implementation | Completed |
| Beta 0.1 | Stabilise BIOS feedback implementation | In progress |
| Beta 0.2 | Explore distinguishable feedback patterns | Planned |
| Beta 0.3 | Improve navigation reliability and configuration | Planned |
| Beta 0.4 | Accessibility evaluation | Planned |
| Beta 1.0 | Documented stable BIOS release | Planned |

## 10. Project Direction

The long-term objective is to develop a maintainable and extensible accessibility mechanism for GRUB.

The design direction is event-based rather than tied to individual operating-system identities. Feedback should communicate what is happening in the bootloader, allowing users to learn a consistent navigation model.

Future work will investigate:

- A reusable menu accessibility event interface.
- A modular audio pattern engine.
- Architecture-specific audio backends.
- Configurable feedback behaviour.
- Compatibility with upstream GRUB development.

## 11. Contributing

Technical reviews, architecture discussions, testing feedback and accessibility research contributions are welcome.

Areas where contributions would be particularly useful:

- GRUB menu architecture and lifecycle analysis.
- BIOS PC Speaker implementation.
- GRUB platform compatibility.
- Bootloader testing and debugging.
- Accessibility interaction design.
- Testing with visually impaired users.

Please review the technical design and implementation documentation before proposing architectural changes.

---

**Project:** AC-GRUB
**Focus:** Bootloader accessibility, GNU GRUB, BIOS PC Speaker
**Development:** Experimental open-source engineering project.
