# GRUB Accessibility
## Technical Design v0.1 — Preliminary

**Project:** Accessible boot-menu navigation
**Target baseline:** GRUB 2.06-2ubuntu7.2 (Accessible Coconut 22.04.04)
**Reference implementation:** Current upstream GRUB master
**Status:** Research completed for initial architecture; implementation design under review

---

## 1. Problem statement

Blind and visually impaired users cannot reliably determine which boot entry is selected in a conventional GRUB menu.

Users may have to memorize the number of Up or Down key presses needed to reach an operating system. This creates unnecessary cognitive load and makes boot-menu navigation difficult.

The project aims to provide accessible feedback when users navigate GRUB boot entries.

## 2. Goals

- Announce or otherwise communicate the initially selected boot entry.
- Provide feedback when the selected entry changes.
- Support navigation using Up, Down, Home, End, Page Up and Page Down.
- Support nested menus and menu refreshes.
- Avoid duplicate feedback when selection does not change.
- Preserve normal GRUB boot and navigation behaviour.
- Investigate speech output as well as non-speech audio feedback.

## 3. Existing technical findings

### 3.1 Menu architecture

Relevant upstream source:

- `grub-core/normal/menu.c`
- `include/grub/menu.h`
- `include/grub/menu_viewer.h`

The menu core maintains the selected entry as an index.

`menu_set_chosen_entry()` broadcasts selection changes to registered menu viewers.

`grub_menu_get_entry()` maps an index to a linked-list menu entry. The entry's `title` field contains its human-readable title.

Initial selection is passed to `menu_init()`. It is provided to both text and graphical viewers during their initialization, rather than through `menu_set_chosen_entry()`.

### 3.2 Viewer lifecycle

The text and graphical viewers register through `grub_menu_register_viewer()`.

The menu core destroys registered viewers through `menu_fini()`.

Accessibility feedback should not depend on a particular visual viewer being active.

### 3.3 Audio infrastructure

Relevant source:

- `grub-core/commands/i386/pc/play.c`
- `include/grub/speaker.h`
- `include/grub/i386/pit.h`
- `grub-core/Makefile.core.def`

The existing `play` command uses the PC speaker interface to produce tones. Its playback loop waits for note durations and polls for keyboard input.

The lower-level `grub_speaker_beep_on()` and `grub_speaker_beep_off()` functions offer a potential basis for short feedback signals.

These interfaces use x86 PIT and I/O-port operations. They must not be assumed portable to all GRUB architectures.

### 3.4 Feasibility experiment

In the Accessible Coconut Live ISO running under QEMU BIOS mode:

- `insmod play` succeeded.
- A 440 Hz tone was audible.
- An 880 Hz tone was audible.
- Sequential tones were audible.
- QEMU successfully routed the emulated PC-speaker output to the host.

This establishes initial PC-speaker feasibility in the tested environment. It does not establish physical-hardware or UEFI compatibility.

## 4. Proposed architecture

Separate the accessibility mechanism from visual menu rendering.

**Menu core**
- Tracks the current selected entry.
- Detects actual selection changes.
- Handles initial selection and menu lifecycle.

**Accessibility notification mechanism**
- Receives the selected menu entry.
- Avoids repeated notifications for an unchanged selection.
- Handles initial selection, navigation, nested menus and refreshes.

**Feedback backend**
- Provides non-speech audio feedback initially.
- Keeps architecture-specific speaker operations outside generic menu code.

**Future speech backend**
- Investigates whether speech synthesis is practical within GRUB's runtime, memory and module constraints.
- Is not part of the first implementation commitment.

The exact notification API and module boundaries remain open design decisions.

## 5. Functional requirements

| ID | Requirement |
|---|---|
| FR-01 | Provide feedback for the initial selected entry |
| FR-02 | Provide feedback when selection changes |
| FR-03 | Avoid duplicate feedback for unchanged selection |
| FR-04 | Support all standard menu navigation keys |
| FR-05 | Support nested menus |
| FR-06 | Handle menu refresh and viewer teardown safely |
| FR-07 | Define behaviour for hidden menus and automatic boot |
| FR-08 | Provide a configurable accessibility mechanism |
| FR-09 | Preserve ordinary GRUB operation when accessibility is disabled |

## 6. Non-functional requirements

- Feedback must not make keyboard navigation unresponsive.
- Audio playback must be short and interruptible where practical.
- Failure of the audio backend must not prevent normal booting.
- Architecture-specific code must remain isolated.
- The implementation should be maintainable and suitable for upstream review.

## 7. Open research questions

1. Should selection notifications use a separate callback mechanism or an extension of the existing viewer interface?
2. Can speech synthesis run reliably in GRUB without relying on the operating system?
3. What feedback patterns are understandable and distinguishable to blind users?
4. Which x86 platforms expose usable PC-speaker functionality?
5. What is the appropriate UEFI feedback strategy?
6. How should timeout countdowns and automatic boot be communicated?
7. What accessibility preferences should users be able to configure?

## 8. Initial implementation plan

**Phase A — Selection notification prototype**
- Add a notification mechanism for initial selection and subsequent changes.
- Avoid duplicate notifications.
- Test navigation and menu lifecycle.

**Phase B — Tone backend**
- Implement short, non-blocking or safely interruptible feedback.
- Keep speaker operations architecture-specific.
- Provide a graceful fallback when unavailable.

**Phase C — Evaluation**
- Test BIOS and UEFI separately.
- Test QEMU and physical hardware.
- Evaluate feedback patterns with visually impaired users.

**Phase D — Speech investigation**
- Research possible speech engines and their runtime dependencies.
- Decide whether speech belongs in GRUB itself or requires a different approach.

**Phase E — Upstream preparation**
- Refine implementation, documentation, tests and configuration.
- Prepare a technical proposal for upstream GRUB maintainers.

## 9. Current status

The menu architecture and existing PC-speaker mechanism have been investigated. Initial audible feedback has been demonstrated in QEMU BIOS mode.

The notification API, speech strategy, hardware portability and user-tested feedback design remain unresolved.

**Design status: Preliminary v0.1 — ready for architecture review, not yet implementation-approved.**
