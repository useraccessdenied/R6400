#!/bin/sh
# Runs inside the build container, from the openwrt/ directory.
set -e
./scripts/feeds update -a
./scripts/feeds install -a
cat > .config <<'CFG'
CONFIG_TARGET_bcm53xx=y
CONFIG_TARGET_bcm53xx_generic=y
CONFIG_TARGET_bcm53xx_generic_DEVICE_netgear_r6400-v1=y
CONFIG_PACKAGE_luci=y
CFG
make defconfig
make download -j16
make -j"$(nproc)"
