# TWRP Device Tree — Realme Note 50 (RMX3834 / RE5C9F)

Minimal **TWRP 12.1 (Android 12.1)** device tree for the **Realme Note 50 (RMX3834)**, codename **RE5C9F**, powered by the **Unisoc T612 (ums9230)** platform with board name **ums9230_hulk**.

Recovery is built **exclusively as a `vendor_boot.img`** (boot header version 4). The `boot` partition is left untouched, so a patched/rooted `boot_a` does not conflict with recovery.

---

## Device Specifications

| Property | Value |
| --- | --- |
| Marketing name | Realme Note 50 |
| Model / device | RMX3834 / `RE5C9F` |
| SoC | Unisoc T612 (`ums9230`) |
| Board / hardware | `ums9230_hulk` |
| Architecture | ARM64 (`arm64-v8a`, 64-bit binder) |
| Kernel | GKI 5.15.x (prebuilt, generic boot image) |
| Partition layout | Dynamic partitions (`super`) + A/B slots |
| File systems | `erofs` (logical system partitions), `f2fs` / `ext4` (userdata) |
| Recovery target | `vendor_boot.img` (header v4, 100 MiB partition) |
| Display density | 320 DPI, `RGBX_8888` |
| Backlight | `/sys/class/backlight/sprd_backlight/brightness` |

---

## Features

- **Vendor Boot Recovery** — TWRP recovery resources are merged into the vendor ramdisk of `vendor_boot.img`; no `recovery` partition is required.
- **Stock-compatible `vendor_boot` header** — header version 4, `4096` page size, `0x05400000` ramdisk offset, `0x00000100` tags offset, `0x01f00000` DTB offset, and the real stock device DTB.
- **Vendor kernel modules** — all prebuilt `.ko` modules under `recovery/root/vendor/lib/modules` (153 kernel modules plus module metadata files) are packed into `/vendor/lib/modules` and loaded during `early-init` by `init.recovery.ums9230_hulk.rc`.
- **Dynamic partitions & EROFS** — supports reading `super` logical partitions formatted with EROFS.
- **FBE v2 decryption support** — configured for Android File-Based Encryption v2 and metadata decryption on `/data`.
- **LZ4 ramdisk compression** — uses `lz4 -l -12 --favor-decSpeed` legacy format compatible with the 5.15 GKI kernel.
- **Verified Boot aware** — builds an AVB hash footer for the `vendor_boot` partition sized to `104857600` bytes.
- **Touch, display and USB configfs** — includes `hbtp_vm` input blacklist, portrait HDPI theme, brightness control, and Unisoc USB gadget setup.
- **Extra languages, repack tools, resetprop, toolbox** enabled by default.

---

## Repository Structure

```text
.
├── .github/
│   └── workflows/
│       └── build.yml                          # GitHub Actions build pipeline
├── device/
│   └── realme/
│       └── RE5C9F/
│           ├── Android.mk
│           ├── AndroidProducts.mk
│           ├── BoardConfig.mk                 # Board / recovery / vendor_boot configuration
│           ├── device.mk                      # Product packages & boot control HAL
│           ├── twrp_RE5C9F.mk                 # TWRP product makefile
│           ├── recovery.fstab                 # Recovery partition table
│           ├── prebuilt/
│           │   └── dtb.img                    # Real DTB extracted from stock vendor_boot
│           └── recovery/
│               └── root/
│                   ├── init.recovery.ums9230_hulk.rc
│                   ├── init.recovery.ums9230.rc
│                   ├── init.recovery.common.rc
│                   ├── ueventd.*.rc
│                   ├── *.rc
│                   └── vendor/lib/modules/     # Prebuilt Unisoc kernel modules
└── README.md
```

---

## Build Requirements

- Ubuntu 22.04 (or similar Linux distribution)
- At least 16 GB RAM (32 GB recommended), 4+ CPU cores
- ~150 GB free disk space for the AOSP/TWRP source tree and build output
- `repo`, `git`, `python3`, `openjdk-11`/`17`, `lz4`, `bc`, `bison`, `flex`, `gperf`, and standard build tooling

### TWRP 12.1 Manifest

This tree is built against the **minimal TWRP AOSP manifest** for `twrp-12.1`:

- Manifest: `https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp` branch `twrp-12.1`
- Build system: `TeamWin/android_build` branch `android-12.1`
- TWRP vendor: `TeamWin/android_vendor_twrp` branch `android-12.1`

---

## Building

### Option 1 — GitHub Actions (Recommended)

The repository includes a ready-to-use workflow at `.github/workflows/build.yml`.

1. Push your changes to the `main` branch.
2. Open **Actions → Build TWRP for RMX3834 → Run workflow**.
3. Wait for the run to finish and download the artifact:
   - Artifact name: **`TWRP-RMX3834-vendor_boot`**
   - Contains: **`vendor_boot.img`**

The workflow syncs the minimal TWRP 12.1 manifest, copies this device tree into the source tree, runs `lunch twrp_RE5C9F-eng`, and builds `mka vendorbootimage`.

### Option 2 — Local Build

```bash
# 1. Install repo tool
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod +x ~/bin/repo
export PATH="$HOME/bin:$PATH"

# 2. Initialize the TWRP 12.1 source tree
mkdir -p ~/twrp && cd ~/twrp
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c -j"$(nproc --all)" --force-sync --no-clone-bundle --no-tags

# 3. Copy the device tree
cp -r /path/to/TWRP_RMX3834/device ~/twrp/

# 4. Build vendor_boot.img
cd ~/twrp
source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_RE5C9F-eng
mka vendorbootimage -j"$(nproc --all)"
```

The output image will be located at:

```text
out/target/product/RE5C9F/vendor_boot.img
```

---

## Flashing

Flash the generated image to the **`vendor_boot`** partition of your device (slot `a` or `b`, matching your active slot). Use your preferred method — for example, fastboot from a PC:

```bash
fastboot flash vendor_boot_a out/target/product/RE5C9F/vendor_boot.img
fastboot reboot recovery
```

Or from a rooted shell on the device:

```bash
dd if=/sdcard/vendor_boot.img of=/dev/block/by-name/vendor_boot_a
```

> **Warning**
> - Always verify your active slot (`getprop ro.boot.slot_suffix`) and back up your stock `vendor_boot` image before flashing.
> - Never flash this image to `boot` or `recovery`; the device uses a dedicated `vendor_boot` partition and recovery lives there exclusively.
> - Flashing custom images may void your warranty and can brick the device if done incorrectly. Proceed at your own risk.

---

## Key Build Configuration

Selected variables from `device/realme/RE5C9F/BoardConfig.mk`:

| Variable | Value |
| --- | --- |
| `BOARD_BOOT_HEADER_VERSION` | `4` |
| `BOARD_KERNEL_BASE` | `0x00000000` |
| `BOARD_KERNEL_OFFSET` | `0x00008000` |
| `BOARD_RAMDISK_OFFSET` | `0x05400000` |
| `BOARD_KERNEL_TAGS_OFFSET` | `0x00000100` |
| `BOARD_DTB_OFFSET` | `0x01f00000` |
| `BOARD_KERNEL_PAGESIZE` | `4096` |
| `BOARD_KERNEL_CMDLINE` | `console=ttyS1,115200n8 bootconfig bootconfig` |
| `BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE` | `104857600` |
| `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT` | `true` |
| `BOARD_RAMDISK_USE_LZ4` | `true` |
| `BOARD_USES_GENERIC_KERNEL_IMAGE` | `true` |
| `TARGET_NO_KERNEL` | `true` |
| `BOARD_AVB_ENABLE` | `true` |

### DTB Note

The prebuilt DTB in `device/realme/RE5C9F/prebuilt/dtb.img` is extracted from the stock `vendor_boot_a` image (`dtb_size = 134558` bytes, offset `0x01f00000`). It contains the 64-byte Unisoc vendor header followed by the flattened device tree (`0xd00dfeed`).

---

## Recovery Notes

- The active board RC file is `init.recovery.ums9230_hulk.rc`, matched via `ro.hardware=ums9230_hulk`. It imports `init.recovery.common.rc` and loads the required Unisoc kernel modules from `/vendor/lib/modules` before recovery starts.
- Because recovery is packed into `vendor_boot`, the recovery ramdisk is composed from the vendor ramdisk staging directory plus the recovery root. No standalone `recovery.img` is produced.
- For FBE v2 decryption, the correct screen lock credentials are required at the TWRP password prompt.
- If the device fails to boot recovery, re-check the active slot and confirm the stock DTB / `vendor_boot` partition were not modified incorrectly.

---

## Credits & Disclaimer

- **TWRP** — TeamWin Recovery Project.
- **Device tree & build configuration** — maintained for the Realme Note 50 `RMX3834` (`RE5C9F`).

This is a community device tree. Realme, Unisoc, and TWRP are trademarks of their respective owners. This project is not affiliated with or endorsed by Realme or Unisoc. Use at your own risk.
