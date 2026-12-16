#!/usr/bin/env bash
# if you got any error while running this script use bash in the prefix eg. bash ./run-ac.sh . because the erro occures if you are using diff shell.
set -euo pipefail

# Accessible Coconut - GRUB Accessibility Lab
# Location: /home/patrick/AC_res

LAB_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

ISO="$LAB_DIR/Accessible-Coconut-22.04.04-amd64.iso"
DISK="$LAB_DIR/ac-lab.qcow2"

MEMORY="6G"
CPUS="4"

# Select KVM when available; otherwise use software emulation.
if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    ACCEL="kvm"
else
    ACCEL="tcg"
fi

# Audio modes:
# pa  = Live PulseAudio output
# wav = Record PC speaker output to WAV

AUDIO_BACKEND="${AUDIO_BACKEND:-pa}"

if [[ ! -f "$ISO" ]]; then
    echo "ERROR: Accessible Coconut ISO not found: $ISO"
    exit 1
fi

if [[ ! -f "$DISK" ]]; then
    echo "ERROR: VM disk not found: $DISK"
    exit 1
fi

echo "========================================"
echo " Accessible Coconut - GRUB Research Lab"
echo "========================================"
echo "ISO       : $ISO"
echo "Disk      : $DISK"
echo "Memory    : $MEMORY"
echo "CPUs      : $CPUS"
echo "Accel     : $ACCEL"
echo "Audio     : $AUDIO_BACKEND"
echo "========================================"

AUDIO_ARGS=()

case "$AUDIO_BACKEND" in
    pa)
        AUDIO_ARGS=(
            -audiodev pa,id=grubspk
        )
        ;;
    wav)
        AUDIO_ARGS=(
            -audiodev wav,id=grubspk,path="$LAB_DIR/ac-grub-speaker.wav"
        )
        ;;
    *)
        echo "ERROR: Unsupported audio backend: $AUDIO_BACKEND"
        exit 1
        ;;
esac

exec qemu-system-x86_64 \
    -name "Accessible-Coconut-GRUB-Lab" \
    -machine "pc,accel=$ACCEL,pcspk-audiodev=grubspk" \
    "${AUDIO_ARGS[@]}" \
    -m "$MEMORY" \
    -smp "$CPUS" \
    -device intel-hda \
    -device hda-duplex,audiodev=grubspk \
    -nic user,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:2222-:22 \
    -vga std \
    -display gtk \
    -drive "file=$DISK,format=qcow2,if=virtio" \
    -cdrom "$ISO" \
    -boot order=d
