# TWRP Device Tree for KeenPlus C4 (MT6762 / MT6765)

**English** | [简体中文](README_zh.md)

Team Win Recovery Project (`twrp-12.1`) device tree for **KeenPlus C4** (`alps/C4`, MediaTek MT6762 / MT6765 Helio P22, A/B Dynamic Partitions, Recovery-as-Boot).

## Device Specifications

| Specification | Details |
| :--- | :--- |
| Device / Codename | KeenPlus C4 (`alps/C4`, `k62v1_64_bsp`) |
| SoC | MediaTek MT6762 / MT6765 (Helio P22, 8× Cortex-A53) |
| Display | 720 × 1280, 320 dpi, `BGRA_8888` |
| Partition Layout | A/B (`boot_a`/`boot_b` 32 MiB, `vendor_boot_a`/`vendor_boot_b` 64 MiB), Dynamic Partitions (`super` ~4.63 GiB) |
| Encryption | FBEv2 (`aes-256-xts:aes-256-cts:v2`) + Metadata encryption (`/metadata/vold/metadata_encryption`) |
| Prebuilt Stock Kernel | Stock 4.19.191 (`prebuilt/kernel`, patched for SELinux permissive compatibility on user-build GSIs) |

## Features

- Full Chinese (`zh_CN`) and English UI with default language loaded before decryption (`patches/0001-load-default-language-before-decrypt.patch`)
- Full FBEv2 decryption across Android 12–17 GSIs via software Keymaster 4.1 & Gatekeeper 1.0 (`PLATFORM_VERSION=99.87.36`, `PLATFORM_SECURITY_PATCH=2099-12-31`)
- MTP, ADB, Fastbootd, A/B slot switching, Virtual A/B snapshot support
- Touch, display backlight control, battery charging, and microSD/TF card support
- GKI 6.18 single-plane DRM compatibility patch (`patches/0002-c4-drm-single-plane.patch`) for integration with [android_common_kernel_6.18_for_mt6765](https://github.com/coolzyd9107/android_common_kernel_6.18_for_mt6765)

## Prebuilt Releases & Flashing (Stock 4.19 Kernel)

Download ready-to-flash **stock-kernel + TWRP** `boot` images from the [Releases](../../releases) page. Because stock firmware uses Boot Header v2 (no `vendor_boot` partition), you only need to flash `boot_a`:

```bash
fastboot flash boot_a twrp-c4-stock-boot_a.img
fastboot reboot recovery
```

> If your device is on completely untouched stock `vbmeta` with AVB enabled, disable AVB verification once (`fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta_a.img`); if AVB is already disabled (e.g. for GSI), flashing `boot_a` alone is sufficient.
>
> **For Android 17 GKI 6.18 users**: Do **not** flash the stock-4.19 TWRP `boot_a.img` over a GKI 6.18 installation. Use the GKI 6.18 releases in [android_common_kernel_6.18_for_mt6765](https://github.com/coolzyd9107/android_common_kernel_6.18_for_mt6765/releases) (`vendor_boot_a_twrp.img` + `vbmeta_a_twrp.img`).

## Cloud Build (GitHub Actions)

This repository includes [`.github/workflows/build-twrp.yml`](.github/workflows/build-twrp.yml) to automatically compile `twrp-c4-stock-boot_a.img` (32 MiB) and `ramdisk-recovery.cpio.zst` on GitHub Actions:

1. Open the **Actions** tab and select **Build KeenPlus C4 TWRP (Stock 4.19 Kernel)**.
2. Click **Run workflow** (optionally specify `release_tag` to publish a GitHub Release automatically).
3. Download the build artifact containing `twrp-c4-stock-boot_a.img`, `ramdisk-recovery.cpio.zst`, and `SHA256SUMS.txt`.

## Building from Source (`twrp-12.1`)

```bash
mkdir twrp && cd twrp
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c --no-clone-bundle --no-tags -j$(nproc)

git clone https://github.com/coolzyd9107/twrp_device_tree_keenplus_c4.git device/alps/C4

# Apply recovery patches (pre-decrypt default language + GKI 6.18 single-plane DRM support)
git -C bootable/recovery apply ../../device/alps/C4/patches/*.patch

source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_C4-eng
mka bootimage
```

The output image is written to `out/target/product/C4/boot.img` (32 MiB, AVB-signed, Header v2, stock 4.19 kernel + TWRP).

## License

This device tree is licensed under the **Apache License, Version 2.0** (`LICENSE`), consistent with AOSP and TWRP device trees. Prebuilt vendor/stock blobs in `prebuilt/` and `recovery/root/` remain subject to their respective upstream/vendor copyrights and licenses (see [`NOTICE`](NOTICE)).
