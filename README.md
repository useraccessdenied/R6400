# OpenWrt on the Netgear R6400 v1

Findings from recovering one R6400 v1 (U12H332T00, BCM4708A0) and running OpenWrt on it. Last updated 2026-12-26.

## Status

| Item | State |
|---|---|
| OpenWrt support | In `main` since 2026-10 (`netgear_r6400-v1`); not in the 25.12 releases |
| Running on this unit | `main` 15fe214d plus [openwrt/openwrt#26717](https://github.com/openwrt/openwrt/pull/26717) (`b43-next`, head bded4161). Both were current on 2026-12-26 |
| Ethernet | LAN1 verified; other ports not plug-tested here |
| 2.4 GHz (BCM4331) | Works, access point up |
| 5 GHz (BCM4360) | Driver works, but this unit's radio is very weak (hardware fault) |
| USB 3.0 / 2.0 | Controllers come up; no device tested; storage drivers not installed |
| Hardware NAT | Not in this build |

## Documents

- [docs/recovery.md](docs/recovery.md): unbricking with `nmrpflash`, and the pitfalls we hit
- [docs/openwrt.md](docs/openwrt.md): building, flashing, what is missing, the 5 GHz fault
- [docs/performance.md](docs/performance.md): Tailscale, WireGuard and hardware NAT
- [ATTRIBUTION.md](ATTRIBUTION.md): whose work this builds on
- [R6400.md](R6400.md): hardware data from WikiDevi

`R6400/` and `IMPLEMENTATION.md` hold the first porting attempt. It is **obsolete and broken**; use upstream.
