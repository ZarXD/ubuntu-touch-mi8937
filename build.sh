#!/bin/bash
set -xe

# 1. Clone kernel + toolchains via UBports build tools (-c = clone only)
./build/build.sh -c

KDIR="workdir/downloads/kernel_msm-4.19"
if [ ! -d "$KDIR" ]; then
    KDIR="$(find workdir/downloads -maxdepth 2 -type d -name 'kernel_msm-4.19' | head -n 1)"
fi

# 2. Fetch Mi-Thorium 4.19 devicetree, techpack, and prima WLAN modules
clone_sub() {
    local url="$1" branch="$2" dest="$3"
    if [ ! -d "$KDIR/$dest" ] || [ -z "$(ls -A "$KDIR/$dest" 2>/dev/null)" ]; then
        rm -rf "$KDIR/$dest"
        git clone --depth=1 -b "$branch" "$url" "$KDIR/$dest"
    fi
}

clone_sub "https://github.com/Mi-Thorium/kernel_devicetree_msm-4.19.git"          "dts/master"                                 "arch/arm64/boot/dts/vendor-legacy"
clone_sub "https://github.com/Mi-Thorium/kernel_devicetree_xiaomi-msm8937.git"  "dts/mi8937/4.19/master"                     "arch/arm64/boot/dts/xiaomi-msm8937"
clone_sub "https://github.com/Mi-Thorium/kernel_devicetree_xiaomi-sdm439.git"   "dts/mi439/4.19/master"                      "arch/arm64/boot/dts/xiaomi-sdm439"
clone_sub "https://github.com/Mi-Thorium/kernel_techpack_xiaomi-msm8937.git"    "techpack/mi8937/4.19/master"                "techpack/xiaomi-msm8937"
clone_sub "https://github.com/Mi-Thorium/kernel_techpack_xiaomi-sdm439.git"     "techpack/mi439/4.19/master"                 "techpack/xiaomi-sdm439"
clone_sub "https://github.com/Mi-Thorium/kernel_techpack_audio-legacy.git"      "audio/4.19/mithorium/master"                "techpack/audio-legacy"
clone_sub "https://github.com/Mi-Thorium/kernel_techpack_camera-legacy.git"     "camera/LA.UM.8.6.r1-05300-89xx.0/4.19/mithorium" "techpack/camera-legacy"
clone_sub "https://github.com/Mi-Thorium/kernel_techpack_camera-legacy.git"     "camera/LA.UM.5.3-10610-89xx.0/4.19/mithorium"    "techpack/camera-legacy-m"
clone_sub "https://github.com/Mi-Thorium/vendor_qcom_opensource_wlan_prima.git" "wlan/LA.UM.9.6.4/mithorium/master"          "drivers/staging/prima"

# 3. Assemble Mi8937 4.19 defconfig + Mi-Thorium fragments + Halium 11 / UT 24.04 options
CFGDIR="$KDIR/arch/arm64/configs"
OUT_DEFCONFIG="$CFGDIR/mi8937_halium_defconfig"

cat \
    "$CFGDIR/vendor/msm8937-perf_defconfig" \
    "$CFGDIR/vendor/common.config" \
    "$CFGDIR/vendor/feature/android-12.config" \
    "$CFGDIR/vendor/feature/compat-vdso.config" \
    "$CFGDIR/vendor/feature/exfat.config" \
    "$CFGDIR/vendor/feature/kprobes.config" \
    "$CFGDIR/vendor/feature/lmkd.config" \
    "$CFGDIR/vendor/feature/wireguard.config" \
    "$CFGDIR/vendor/msm8937-legacy.config" \
    "$CFGDIR/vendor/xiaomi/msm8937/common.config" \
    "$CFGDIR/vendor/xiaomi/msm8937/mi8937.config" \
    > "$OUT_DEFCONFIG"

cat >> "$OUT_DEFCONFIG" <<'EOF'

# --- Halium 11 / Ubuntu Touch 24.04 (Noble) requirements ---
CONFIG_DEVTMPFS=y
CONFIG_DEVTMPFS_MOUNT=y
CONFIG_BLK_DEV_LOOP=y
CONFIG_BLK_DEV_DM=y
CONFIG_EROFS_FS=y
CONFIG_SYSVIPC=y
CONFIG_POSIX_MQUEUE=y
CONFIG_FHANDLE=y
CONFIG_NAMESPACES=y
CONFIG_UTS_NS=y
CONFIG_IPC_NS=y
CONFIG_USER_NS=y
CONFIG_PID_NS=y
CONFIG_NET_NS=y
CONFIG_CGROUPS=y
CONFIG_CGROUP_FREEZER=y
CONFIG_CGROUP_PIDS=y
CONFIG_CGROUP_DEVICE=y
CONFIG_CGROUP_CPUACCT=y
CONFIG_CGROUP_SCHED=y
CONFIG_MEMCG=y
CONFIG_MEMCG_SWAP=y
CONFIG_MEMCG_SWAP_ENABLED=y
CONFIG_BLK_CGROUP=y
CONFIG_DEVPTS_MULTIPLE_INSTANCES=y
CONFIG_TMPFS_POSIX_ACL=y
CONFIG_TMPFS_XATTR=y
CONFIG_UNIX98_PTYS=y
CONFIG_VT=y
CONFIG_VT_CONSOLE=y
CONFIG_VT_HW_CONSOLE_BINDING=y
CONFIG_ANDROID_BINDERFS=y
CONFIG_SQUASHFS=y
CONFIG_SQUASHFS_XZ=y
CONFIG_SQUASHFS_LZ4=y
CONFIG_OVERLAY_FS=y
CONFIG_SECURITY_APPARMOR=y
CONFIG_SECURITY_APPARMOR_BOOTPARAM_VALUE=1
CONFIG_SECURITY_APPARMOR_HASH=y
CONFIG_DEFAULT_SECURITY_APPARMOR=y
CONFIG_AUDIT=y
CONFIG_INET_DIAG=y
CONFIG_INET_TCP_DIAG=y
CONFIG_INET_UDP_DIAG=y
CONFIG_PACKET_DIAG=y
CONFIG_UNIX_DIAG=y
CONFIG_NETLINK_DIAG=y
CONFIG_USB_CONFIGFS_RNDIS=y
CONFIG_USB_CONFIGFS_ECM=y
CONFIG_USB_CONFIGFS_F_FS=y
# MSM8917/8937 has no IPA HW; disable rndis_ipa so standard USB RNDIS works
# CONFIG_USB_CONFIGFS_RNDIS_IPA is not set
# CONFIG_USB_F_RNDIS_QC is not set
CONFIG_RFKILL=y
# Disable SELinux & SMACK and fix Mi-Thorium's 'apparmour' typo in CONFIG_LSM so AppArmor is the sole active LSM
# CONFIG_SECURITY_SELINUX is not set
# CONFIG_SECURITY_SMACK is not set
CONFIG_NETWORK_SECMARK=y
CONFIG_LSM="lockdown,yama,loadpin,safesetid,integrity,apparmor,bpf"
CONFIG_DEFAULT_SECURITY="apparmor"
# Disable strict Werror on newer clang if needed
# CONFIG_CC_WERROR is not set
EOF

# 4. Run full UBports build
./build/build.sh "$@"
