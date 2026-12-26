# Tailscale, WireGuard and hardware NAT

Researched 2026-12-26. Figures marked *measured here* are ours; the rest are other people's.

## The limit: no SIMD, no crypto engine

The BCM4708 has no NEON and no VFP (`/proc/cpuinfo` here: `half thumb fastmult edsp tls`), and mainline exposes no crypto engine for it. ChaCha20-Poly1305, used by WireGuard and Tailscale, runs on the two 800 MHz cores. **Nothing accelerates it in hardware.**

## Tailscale storage (measured here)

| | Size |
|---|---|
| `tailscale` 1.106.5 package, installed | 28.8 MB |
| Free overlay on this unit | 15.7 MB |
| Image without Tailscale | 9.31 MB |
| Image with Tailscale built in | 17.56 MB (+8.3 MB) |

`apk add` cannot fit it. Build it into the image (`CONFIG_PACKAGE_tailscale=y`), where squashfs compresses it; we estimate the overlay would shrink by about 8 MB. That image was built but **not flashed**. The feed already combines both binaries and omits several features ([Makefile](https://github.com/openwrt/packages/blob/master/net/tailscale/Makefile)).

## Tailscale CPU and memory

Not measured, and we found no benchmark for this SoC. The router reported 151 MB of 248 MB available before Tailscale.

Tailscale always uses userspace `wireguard-go`, not kernel WireGuard ([tailscale#426](https://github.com/tailscale/tailscale/issues/426)), so expect it to be clearly slower than kernel WireGuard and to load both cores during transfers. That is an inference, not a measurement.

## WireGuard throughput

[cyyself/wg-bench](https://github.com/cyyself/wg-bench) lists **140 Mbit/s** for an RT-AC68U (BCM5301X, 2x 1.0 GHz, OpenWrt 24.10.2). It runs both tunnel ends on one device, and this router is 800 MHz, so treat it as a rough guide only.

## What helps VPN speed

- Prefer kernel WireGuard over Tailscale when throughput matters.
- For Tailscale subnet router or exit node: `ethtool -K <wan> rx-udp-gro-forwarding on rx-gro-list off` ([Tailscale guide](https://tailscale.com/docs/reference/best-practices/performance)). `bcm53xx` disables GRO by default, so test the effect.
- Keep packet steering on (it is on by default here) and set MTU to avoid fragmentation.
- Untested here: none of these.

## Hardware NAT (Broadcom flow accelerator)

Not in OpenWrt `main`. [#26789](https://github.com/openwrt/openwrt/pull/26789) (depends on [#25131](https://github.com/openwrt/openwrt/pull/25131)) is open. egc112 packages it as the [performance kit](https://github.com/egc112/Broadcom/tree/main/bcm53xx-performance-kit).

To enable: build with the kit, turn on software **and** hardware flow offloading (firewall `flow_offloading=1`, `flow_offloading_hw=1`), then reboot.

The kit's author measured on an R6400 v1 about 940 Mbit/s each way at once through NAT.

- **It does not help VPNs.** Only forwarded wired flows are offloaded, not traffic that the router encrypts or terminates, nor Wi-Fi or PPPoE.
- It changes how the CPU connects to the switch. The kit warns of losing all wired ports on untested boards (v1 is tested). Have working Wi-Fi or `nmrpflash` ready.
- Offloaded flows bypass SQM.

Software flow offloading alone (in stock OpenWrt, off by default) speeds up routed traffic, but not VPN encryption.
