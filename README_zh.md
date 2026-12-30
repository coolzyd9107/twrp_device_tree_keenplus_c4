# KeenPlus C4（MT6762 / MT6765）TWRP 设备树

[English](README.md) | **简体中文**

适用于 **KeenPlus C4**（`alps/C4`，MediaTek MT6762 / MT6765 Helio P22，A/B 动态分区，Recovery-as-Boot）的 Team Win Recovery Project（`twrp-12.1`）设备树源码。

## 设备参数

| 项目 | 规格 |
| :--- | :--- |
| 设备代号 | KeenPlus C4（`alps/C4`，`k62v1_64_bsp`） |
| 处理器 | MediaTek MT6762 / MT6765（Helio P22，8× Cortex-A53） |
| 屏幕 | 720 × 1280，320 dpi，`BGRA_8888` |
| 分区布局 | A/B 双槽位（`boot_a`/`boot_b` 32 MiB，`vendor_boot_a`/`vendor_boot_b` 64 MiB），动态分区（`super` 约 4.63 GiB） |
| 数据加密 | FBEv2（`aes-256-xts:aes-256-cts:v2`）+ 元数据加密（`/metadata/vold/metadata_encryption`） |
| 预置原厂内核 | 原厂 4.19.191（`prebuilt/kernel`，已修补 SELinux 宽容回报以兼容 user 版 GSI） |

## 主要特性

- 完整简体中文（`zh_CN`）与英文界面，并在解密密码界面前预先加载默认语言（`patches/0001-load-default-language-before-decrypt.patch`）
- 内置纯软件 Keymaster 4.1 与 Gatekeeper 1.0，支持 Android 12–17 各版本 GSI 的 FBEv2 解密（`PLATFORM_VERSION=99.87.36`，`PLATFORM_SECURITY_PATCH=2099-12-31`）
- 完整支持 MTP 传输、ADB 调试、Fastbootd、A/B 槽位切换与 Virtual A/B 快照
- 触控、背光调节、电池充电显示与外置 microSD/TF 卡读写正常
- 附带 GKI 6.18 单平面 DRM 兼容补丁（`patches/0002-c4-drm-single-plane.patch`），可直接配合 [android_common_kernel_6.18_for_mt6765](https://github.com/coolzyd9107/android_common_kernel_6.18_for_mt6765) 云编译集成至 Android 17 GKI 6.18 镜像

## 预编译下载与刷入（原厂 4.19 内核）

可直接前往 [Releases](../../releases) 页面下载已验证的**原厂内核 + TWRP** 镜像。原厂 4.19 固件采用 Boot Header v2（不启用 `vendor_boot`），只需单刷 `boot_a` 即可：

```bash
fastboot flash boot_a twrp-c4-stock-boot_a.img
fastboot reboot recovery
```

> 若设备仍处于未关闭 AVB 校验的纯原厂 `vbmeta`，需首次执行一次关闭校验（`fastboot --disable-verity --disable-verification flash vbmeta_a vbmeta_a.img`）；若此前已刷过禁用校验的 `vbmeta`（如已刷 GSI），直接单刷 `boot_a` 即可生效。
>
> **Android 17 GKI 6.18 用户注意**：切勿将本仓库 Release 中的原厂 4.19 内核 `boot_a.img` 直接刷到 GKI 6.18 系统上。请前往 [android_common_kernel_6.18_for_mt6765](https://github.com/coolzyd9107/android_common_kernel_6.18_for_mt6765/releases) 下载带 TWRP 的 GKI 6.18 镜像（`vendor_boot_a_twrp.img` + `vbmeta_a_twrp.img`）。

## GitHub Actions 云编译

本仓库内置 [`.github/workflows/build-twrp.yml`](.github/workflows/build-twrp.yml)，支持云端自动编译 `twrp-c4-stock-boot_a.img`（32 MiB）与 `ramdisk-recovery.cpio.zst`：

1. 打开仓库 **Actions** 页面，选择 **Build KeenPlus C4 TWRP (Stock 4.19 Kernel)**。
2. 点击 **Run workflow**（如需同步发布 Release，可选填 `release_tag`）。
3. 构建完成后下载包含 `twrp-c4-stock-boot_a.img`、`ramdisk-recovery.cpio.zst` 与 `SHA256SUMS.txt` 的产物包。

## 从源码编译（`twrp-12.1`）

```bash
mkdir twrp && cd twrp
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c --no-clone-bundle --no-tags -j$(nproc)

git clone https://github.com/coolzyd9107/twrp_device_tree_keenplus_c4.git device/alps/C4

# 应用 recovery 补丁（解密前加载中文语言 + GKI 6.18 单平面 DRM 兼容）
git -C bootable/recovery apply ../../device/alps/C4/patches/*.patch

source build/envsetup.sh
export ALLOW_MISSING_DEPENDENCIES=true
lunch twrp_C4-eng
mka bootimage
```

编译产物位于 `out/target/product/C4/boot.img`（32 MiB，已 AVB 签名，Header v2，原厂 4.19 内核 + TWRP）。

## 开源协议

本设备树遵循与 AOSP 及 TWRP 一致的 **Apache License 2.0** 协议（见 [`LICENSE`](LICENSE)）。`prebuilt/` 与 `recovery/root/` 中提取的原厂/上游二进制文件分别遵循其原始版权与许可协议（详见 [`NOTICE`](NOTICE)）。
