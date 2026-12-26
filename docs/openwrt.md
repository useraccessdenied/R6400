# OpenWrt on the R6400 v1

Upstream support: [#25786](https://github.com/openwrt/openwrt/pull/25786) (v1), [#25929](https://github.com/openwrt/openwrt/pull/25929) (v2, switch LEDs), [#26631](https://github.com/openwrt/openwrt/pull/26631) (USB LEDs).

## Build

In a checkout of OpenWrt `main`, for both Wi-Fi bands:

```sh
git checkout -b r6400-b43-next 15fe214d
git fetch https://github.com/openwrt/openwrt.git pull/26717/head
git cherry-pick e0849bb3..bded4161
```

The pull request is rebased often, so these hashes can disappear; take its current commits then. Build in a container with [`build-env/`](../build-env) (podman, run from the repo root):

```sh
podman build -t openwrt-build build-env
podman run --rm --userns=keep-id --security-opt label=disable -e HOME=/tmp \
  -v "$PWD/openwrt:$PWD/openwrt" -v "$PWD/build-env/build.sh:/build.sh:ro" -w "$PWD/openwrt" openwrt-build /build.sh
```

`build.sh` overwrites `.config`.

## Flash

- From stock: `nmrpflash` with the `.chk` (see [recovery.md](recovery.md)).
- From OpenWrt: `scp -O` the `.chk` to `/tmp`, `sysupgrade -T` to check it, then `sysupgrade`.
- An official image has no `b43-next`, so upgrading to one loses 5 GHz.

First boot: Wi-Fi is off, LuCI is at `192.168.1.1`, and there is no root password. Set one.

## What works and what is missing

| Feature | State |
|---|---|
| 2.4 GHz | AP up, 802.11n HT20 by default |
| 5 GHz | AP up, VHT80 channel 36; see below |
| WPA3 | Supported by `wpad-basic-mbedtls` (we configured WPA2) |
| WPS | Not in `wpad-basic` |
| USB storage | Add `kmod-usb-storage`, `kmod-usb-storage-uas` and filesystem modules |
| Hardware NAT | Not merged upstream, see [performance.md](performance.md) |
| LEDs | Power and Wi-Fi bands lit; USB and internet configured; WPS and Wi-Fi on/off unused |

Kernel modules must come from the same build as the image; official feed `kmod-*` packages will not match. Userspace packages can come from the feeds.

`b43-next` is unmerged. Its `B43_NEXT_DFS` option enables radar channels with a detector that is not certified; we used channel 36. Its maintainers reported a BCM4331 (2.4 GHz) wedge, with an automatic restart in the version we built.

## Flash layout

This unit: `firmware` partition 0x2040000 (about 32 MiB), overlay 16.7 MB with 15.7 MB free. [egc112 measured](https://github.com/egc112/Broadcom/blob/main/flash-layout.md) a 112 MiB firmware area on another R6400 v1. We have not found out why they differ. One guess is leftover vendor blocks that the `bcm47xxpart` parser treats as partition boundaries; do not erase anything on that guess.

## The 5 GHz fault (this unit only)

Scanned from a Windows laptop 0.5 m away:

| Network | Signal |
|---|---|
| R6400 2.4 GHz | 100 % |
| R6400 5 GHz, channel 36, VHT20 and VHT80 | 11-25 % |
| R6400 5 GHz, channel 149 | not seen |
| Another 5 GHz router | 100 % |

5 GHz was also weak under the stock and FreshTomato firmware, so this is hardware, not `b43-next`. The radio receives nearby networks normally (-41 dBm from a house router). Unchecked suspects: U.FL antenna leads and the 5 GHz power amplifiers or their supply. Other v1 owners should not expect this; a PR tester reported 424 Mbit/s on 5 GHz.
