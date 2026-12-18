#!/usr/bin/env bash
# Convert the completed x86 EFI firmware into importable VM disks.
set -euo pipefail

image_dir="${1:-bin/targets/x86/64}"
command -v qemu-img >/dev/null || { echo 'qemu-img is required (Ubuntu: qemu-utils).' >&2; exit 1; }
[[ -d "$image_dir" ]] || { echo "Image directory does not exist: $image_dir" >&2; exit 1; }
shopt -s nullglob
images=("$image_dir"/*squashfs-combined-efi.img.gz)
[[ ${#images[@]} -gt 0 ]] || { echo 'No squashfs EFI firmware found.' >&2; exit 1; }

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

for image in "${images[@]}"; do
    stem=$(basename "$image" .img.gz)
    raw="$work_dir/$stem.img"
    qcow2="$work_dir/$stem-pve.qcow2"
    vmdk="$work_dir/$stem-esxi.vmdk"
    gzip -dc -- "$image" > "$raw"

    # streamOptimized is a transport disk; import with vmkfstools before use.
    qemu-img convert -f raw -O qcow2 -o compat=1.1 "$raw" "$qcow2"
    qemu-img convert -f raw -O vmdk \
        -o subformat=streamOptimized,compat6=on,adapter_type=lsilogic \
        "$raw" "$vmdk"
    qemu-img check -f qcow2 "$qcow2"
    qemu-img compare -f raw -F qcow2 "$raw" "$qcow2"
    qemu-img compare -f raw -F vmdk "$raw" "$vmdk"
    qemu-img info "$qcow2"
    qemu-img info "$vmdk"

    # Publish only after both conversions have been verified.
    mv -- "$qcow2" "$vmdk" "$image_dir/"
    rm -- "$raw"
done

(
    cd -- "$image_dir"
    sha256sum -- *squashfs-combined-efi.img.gz *squashfs-combined-efi-pve.qcow2 \
        *squashfs-combined-efi-esxi.vmdk > vm-images.sha256
)
