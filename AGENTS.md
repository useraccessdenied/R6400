# Summary
This is an OpenWRT porting project for Netgear R6400 (v1) router. OpenWRT `main` supports Netgear R6400 v1 and v2 (since late 2026); the 25.12 releases do not. But it has support for similar Netgear Routers like R6300, R6350, R6700v2. FreshTomato has support for R6400 and other netgear routers. The goal is to build a working OpenWRT firmware for Netgear R6400.

OpenWRT strictly adheres to using foss drivers. Freshtomato allows use of closed source drivers. I am ok with using non-proprietary drivers if it means I get a working device. I want to use OpenWRT for its ecosystem and rich support.

# About Netgear R6400
- It is a dual band Gigabit router.
- It uses broadcomm soc, so foss driver support is limited.
- We are targetting v1 of R6400 with 800mhz CPU.
- Other key details from wikidevi is mentioned in `R6400.md` file.

# Firmwares
- The `openwrt` folder contains the OpenWRT source code downloaded from `https://git.openwrt.org/openwrt/openwrt.git`.
- OpenWRT branch checked out is `main` (b1a5dd51, 2026-12-25).
- The `freshtomato-arm` firmware contains the Freshtomato firmware downloaded from github.
- The Freshtomato checked out is `2025.5`.
- Both are shallow clones (`openwrt` since 2026-10-01, FreshTomato `--depth=1`).

# Environment
- The Host OS is Arm64 Ubuntu 24.04 LTS
- Package `build-essential` is installed.

# Progress track
- Track current progress in `PROGRESS.md` file.
- Add future progress and todos in this file.

# Implementation documentation
- Document important changes in `IMPLEMENTATION.md` file.
- This file will contain all the changes to build the firmware.
- It will also track all the deviations done compared to other devices.