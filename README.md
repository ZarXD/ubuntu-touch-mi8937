# Ubuntu Touch 24.04 (Noble) for Xiaomi Redmi 5A (`Mi8937` / `riva`)

Experimental **Halium 11 + Ubuntu Touch 24.04 (`24.04-2.x`)** port for Xiaomi Redmi 5A (`riva` / unified `Mi8937`), built with UBports `halium-generic-adaptation-build-tools` and `mi-msm8937/android_kernel_xiaomi_msm8937` (`lineage-18.1`, Linux 4.9).

## Prerequisites

1. Unlocked bootloader + TWRP for `Mi8937` (Retrofit Dynamic Partitions).
2. Flash **LineageOS 18.1 (`Mi8937`)** first to provide the Android 11 `/vendor` partition.
3. Flash `boot.img` (`halium-boot`) and `ubuntu.img` (extracted from `ubuntu.img.zst`) to `userdata` / `ubuntu.img`.
