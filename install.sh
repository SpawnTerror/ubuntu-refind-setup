#!/usr/bin/env bash
set -euo pipefail

FORCE=false
for arg in "$@"; do
    case "$arg" in
        -f|--force) FORCE=true ;;
        -h|--help)
            echo "Usage: ./install.sh [--force]"
            echo "  --force   Install and theme rEFInd even if Windows dual-boot is not detected."
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

# 1. Verify UEFI firmware
if [ ! -d /sys/firmware/efi ]; then
    echo "Error: System is not booted in UEFI mode. rEFInd requires UEFI." >&2
    exit 1
fi

# 2. Detect Windows dual-boot on the EFI System Partition
WINDOWS_DETECTED=false
if sudo test -f /boot/efi/EFI/Microsoft/Boot/bootmgfw.efi; then
    WINDOWS_DETECTED=true
fi

if [ "$WINDOWS_DETECTED" = false ] && [ "$FORCE" = false ]; then
    echo "Single-OS system detected (no Windows Boot Manager found on /boot/efi)."
    echo "Skipping rEFInd installation. Re-run with --force to install anyway."
    exit 0
fi

echo "=== Installing dependencies ==="
sudo apt-get update -qq
sudo apt-get install -y -qq git

echo "=== Installing rEFInd to ESP ==="
echo "refind refind/install_to_esp boolean true" | sudo debconf-set-selections
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq refind

REFIND_DIR="/boot/efi/EFI/refind"
THEME_DIR="$REFIND_DIR/themes/refind-theme-regular"
REFIND_CONF="$REFIND_DIR/refind.conf"

echo "=== Installing dark minimalist theme ==="
sudo mkdir -p "$REFIND_DIR/themes"
sudo rm -rf "$THEME_DIR"
sudo git clone --depth 1 -q https://github.com/bobafetthotmail/refind-theme-regular.git "$THEME_DIR"
sudo rm -rf "$THEME_DIR"/{src,.git,.gitignore,.devcontainer,install.sh}

sudo tee "$THEME_DIR/theme.conf" > /dev/null <<'EOF'
big_icon_size 128
small_icon_size 48
banner themes/refind-theme-regular/icons/128-48/bg_dark.png
selection_big themes/refind-theme-regular/icons/128-48/selection_dark-big.png
selection_small themes/refind-theme-regular/icons/128-48/selection_dark-small.png
font themes/refind-theme-regular/fonts/source-code-pro-extralight-14.png
EOF

echo "=== Updating refind.conf ==="
if [ ! -f "${REFIND_CONF}.bak" ]; then
    sudo cp "$REFIND_CONF" "${REFIND_CONF}.bak"
fi

if ! sudo grep -q "refind-theme-regular/theme.conf" "$REFIND_CONF"; then
    sudo tee -a "$REFIND_CONF" > /dev/null <<'EOF'

# Custom dual-boot cleanup & dark theme
dont_scan_dirs EFI/ubuntu,EFI/Boot
dont_scan_files shimx64.efi,mmx64.efi,fbx64.efi
include themes/refind-theme-regular/theme.conf
EOF
fi

echo "Done. Reboot to verify rEFInd."