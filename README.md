# ubuntu-refind-setup

Idempotent bash script to install [rEFInd](https://www.rodsbooks.com/refind/) on UEFI Ubuntu systems, hide duplicate GRUB/fallback EFI entries, and apply a dark minimalist icon theme (`refind-theme-regular`).

By default, installation runs only when a Windows Boot Manager entry is detected on `/boot/efi`.

## Usage

Run directly without cloning:

```bash
bash <(curl -fsSL [https://raw.githubusercontent.com/SpawnTerror/ubuntu-refind-setup/main/install.sh](https://raw.githubusercontent.com/SpawnTerror/ubuntu-refind-setup/main/install.sh))
```

Or clone and run locally:

```bash
git clone [https://github.com/SpawnTerror/ubuntu-refind-setup.git](https://github.com/SpawnTerror/ubuntu-refind-setup.git)
cd ubuntu-refind-setup
chmod +x install.sh
./install.sh
```

To install on a single-OS machine anyway:

```bash
./install.sh --force
```
