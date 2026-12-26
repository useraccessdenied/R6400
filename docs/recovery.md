# Recovering a dead R6400

Symptom here: steady amber power LED and nothing on the serial adapter. The bootloader was in fact alive; `nmrpflash` reached it. The silence was therefore probably serial wiring or the adapter (not confirmed).

## Method: nmrpflash

[nmrpflash](https://github.com/jclehner/nmrpflash) (0.9.28) talks to the bootloader over Ethernet. No serial console or button is needed.

1. Cable a computer to LAN port 1. Give that port a static address, e.g. `10.164.183.252/24`.
2. `nmrpflash -L` to find the interface.
3. `nmrpflash -i <iface> -a 10.164.183.253 -f <image>.chk`, then power-cycle the router.
4. Wait for `Reboot your device now`, then power-cycle.

The stock image for v1 has board ID `U12H332T00_NETGEAR`. We used Netgear's `V1.0.1.78_1.0.50` (not redistributed here). The OpenWrt `.chk` flashes the same way.

On Windows, install [Npcap](https://npcap.com) in WinPcap-compatible mode. [`tools/windows-nmrpflash/retry.ps1`](../tools/windows-nmrpflash/retry.ps1) retries until the router answers (the parametrised version here has not been re-run).

## Pitfalls we hit

- **VPN or Tailscale subnet routes.** A tailnet route for `192.168.1.0/24` swallowed the TFTP upload: NMRP (layer 2) worked, then `Timeout while waiting for ACK(0)/OACK`. Use a subnet nothing else routes.
- **First uploads can fail.** One upload stopped after about 2.5 MB when the link dropped; the next attempt worked. Cause unknown.
- **Windows drops non-persistent routes** when the link goes down, which makes a healthy router look dead after a reboot.
- A full 33 MB stock image uploads in about two minutes, then the router writes flash and sends keep-alives.

## Serial header

4-pin, 115200 8N1, 3.3 V. The v2's is silkscreened `V G T R` ([openwrt/openwrt#25929](https://github.com/openwrt/openwrt/pull/25929)), which matches the order we inferred on v1; we never got console output. Do not connect V. Check that your USB adapter really drives 3.3 V: one of ours measured 5 V.
