# Netgear R6400 (v1) OpenWRT Implementation

> **Obsolete (2026-12-26).** OpenWrt `main` supports this router as `netgear_r6400-v1`. Do not use the files in `R6400/`; they are kept for reference.
>
> Defects in our port compared with the merged one:
> - Switch (`&srab`) never enabled and no port labels, so no Ethernet.
> - No `02_network`, `01_leds` or `platform.sh` entries (network/MAC setup, LED config, sysupgrade board check).
> - No USB VBUS regulator (GPIO 0).
> - WPS LED is GPIO 10 and Wi-Fi LED is GPIO 11; we had them swapped.
> - GPIO 12 is USB 1 (front, USB 3.0) and GPIO 13 is USB 2; we had the triggers swapped.
> - No switch LED register setup (needs a b53 patch).
> - `kmod-brcmfmac` / `broadcom-wl` advice for 5 GHz is wrong; the path is `kmod-b43-next`.

This directory contains the necessary files to build OpenWRT firmware for the Netgear R6400 v1 router (Board ID: U12H332T00_NETGEAR).

## Hardware Specifications
- **SoC**: Broadcom BCM4708A0 (Dual-Core Cortex-A9 @ 800MHz)
- **Flash**: 128MB NAND
- **RAM**: 256MB DDR3
- **WiFi 2.4GHz**: Broadcom BCM4331 (bgn)
- **WiFi 5GHz**: Broadcom BCM4360 (ac)
- **Switch**: Integrated BCM4708A0
- **Ports**: 1x WAN, 4x LAN (Gigabit)
- **USB**: 1x USB 3.0, 1x USB 2.0

## Files Included
1.  **`r6400.defconfig`**: Minimal OpenWRT configuration file enabling the BCM53xx target, selecting the Netgear R6400 device, and disabling conflicting devices (D-Link DIR-890L).
2.  **`bcm4708-netgear-r6400.dts`**: Device Tree Source file describing the hardware layout (LEDs, Keys, Memory).
3.  **`999-kernel-add-r6400-dts.patch`**: Patch to add the new DTS file to the kernel build system (`arch/arm/boot/dts/broadcom/Makefile`).
4.  **`999-image-add-r6400.patch`**: Patch to add the R6400 device definition to the OpenWRT image generation Makefile (`target/linux/bcm53xx/image/Makefile`).

## Usage Instructions

### 1. Setup Environment
Ensure you have the OpenWRT build environment set up (Prerequisites: `git`, `build-essential`, `libncurses-dev`, `gawk`, `unzip`, `file`, `rsync`, `python3`).

```bash
git clone https://git.openwrt.org/openwrt/openwrt.git
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
```

### 2. Apply Changes
Copy the provided files to their respective locations in the OpenWRT source tree.

**Option A: Manual Placement**
```bash
# Create DTS directory structure
mkdir -p target/linux/bcm53xx/files/arch/arm/boot/dts/broadcom/

# Copy DTS file
cp ../R6400/bcm4708-netgear-r6400.dts target/linux/bcm53xx/files/arch/arm/boot/dts/broadcom/

# Copy Kernel Patch
cp ../R6400/999-kernel-add-r6400-dts.patch target/linux/bcm53xx/patches-6.6/

# Apply Image Makefile Patch (or manually edit)
patch -p1 < ../R6400/999-image-add-r6400.patch
```

**Option B: Apply Configuration**
```bash
# Copy defconfig to .config
cp ../R6400/r6400.defconfig .config

# Expand configuration
make defconfig
```

### 3. Build Firmware
```bash
make -j$(nproc)
```

### 4. Flashing
The build process generates a `.chk` file located at:
`bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-netgear_r6400-squashfs.chk`

This file can be flashed directly from the Netgear stock firmware web interface or using a TFTP client during the bootloader window (CFE).

## Technical Details
- **GPIO Mapping**:
    - **Reset Button**: GPIO 5 (Active Low)
    - **WPS Button**: GPIO 3 (Active Low)
    - **WiFi Button**: GPIO 4 (Active Low)
    - **Power LED (White)**: GPIO 1 (Active Low)
    - **Power LED (Amber)**: GPIO 2 (Active Low)
    - **WAN LED (White)**: GPIO 7 (Active Low)
    - **WAN LED (Amber)**: GPIO 6 (Active Low)
    - **WiFi 2.4G LED**: GPIO 9 (Active Low)
    - **WiFi 5G LED**: GPIO 8 (Active Low)
    - **USB 2.0 LED**: GPIO 12 (Active Low)
    - **USB 3.0 LED**: GPIO 13 (Active Low)
    - **WPS LED**: GPIO 11 (Active High)
    - **WiFi On/Off LED**: GPIO 10 (Active High)

- **WiFi Drivers**:
    - 2.4GHz (BCM4331): `kmod-b43` (Open source)
    - 5GHz (BCM4360): Support is limited in OpenWRT by default due to proprietary nature of `broadcom-wl`. It may require manual installation of `kmod-brcmfmac` (if applicable) or `broadcom-wl`.

