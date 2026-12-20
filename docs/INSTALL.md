# Installation

## Before you start

- A router running **OpenWrt 25.12** with an **ARMv7, ARM64 or x86_64** CPU and **128 MB RAM** or more.
  Run `uname -m` on the router: `armv7l`, `aarch64` and `x86_64` are supported. MIPS is not supported yet.
- Internet on the router's WAN port (the installer downloads a few OpenWrt packages and the SuperWiFi build).
- SSH access to the router **from the phone or laptop you will manage it with**, connected to the router's LAN
  (Wi-Fi or cable).

> [!WARNING]
> After installation, every device on the LAN has to sign in through the portal before it can browse, including your own.
> Only the device you install from can reach the router's management (SSH, LuCI, the dashboard).
> Keep your installing device's Wi-Fi address fixed for this network: turn off "private / random Wi-Fi address" for it.

## Install

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh
```

The installer will:

1. Check the router (OpenWrt, CPU type, memory).
2. Install the OpenWrt packages SuperWiFi needs for traffic control (`tc-full`, `ip-full`, `conntrack`, `kmod-ifb`,
   `kmod-sched-core`, `kmod-sched`).
3. Download the build for your CPU from the latest release and verify its SHA-256 checksum.
4. Install the service (`/etc/init.d/superwifi`), the `sw` tool and the customer portal.
5. Write the configuration `/etc/bago/node.json` with your LAN settings, and lock management access to the device you
   are connected from.
6. Add the dashboard address **10.0.0.2** and the name **admin.superwifi.lan** on the LAN.
7. Move the router's own web interface (LuCI) to the LAN address only (for example `https://192.168.1.1`), so the
   dashboard can use `10.0.0.2`.
8. Start the service, then ask for your **network name** and a **dashboard owner** (username and password, 8 to 72 characters).

When it finishes, open **https://10.0.0.2** from the same device. The browser warns about the certificate the first time:
the router made its own certificate, so accept it once. See [DASHBOARD.md](DASHBOARD.md).

### Unattended install

Every question can be answered in advance:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | \
  SW_NAME="Sunrise WiFi" SW_ADMIN_USER=owner SW_ADMIN_PASS='a-long-password' sh
```

| Variable | Meaning | Default |
|---|---|---|
| `SW_NAME` | Network name shown to customers | asked, or `SuperWiFi` |
| `SW_ADMIN_USER`, `SW_ADMIN_PASS` | First dashboard owner | asked |
| `SW_ADMIN_MAC` | Device allowed to manage the router, e.g. `aa:bb:cc:dd:ee:ff` | the device you are connected from |
| `SW_MAX_SESSIONS` | Devices online at the same time | `100` |
| `SW_VERSION` | A given release, e.g. `v2026.12.19` | latest |

`SW_ADMIN_MAC` is needed when you run the installer from a device the router cannot see on its LAN (for example over the WAN
port); the installer stops and tells you so rather than lock everybody out.

## Upgrade

Run the same command again. Your configuration, cards, subscribers, statistics and dashboard accounts are kept, and
customers who were online are let back in automatically after the restart.

To install a specific version:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | SW_VERSION=v2026.12.19 sh
```

## Uninstall

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh -s -- --uninstall
```

This stops the service, removes its files and network rules, removes the `10.0.0.2` address and restores LuCI's original
listening addresses. Your data stays in `/etc/bago` so a later install picks it up again. To delete the data as well:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh -s -- --uninstall --purge
```

## Manual install

Download `superwifi-linux-<cpu>.tar.gz` and `SHA256SUMS` from the [Releases](https://github.com/saeed-morshidy/superwifi-hotspot/releases)
page, check the file with `sha256sum -c`, copy it to the router, and run `install.sh` there with `SW_BASE_URL` pointing to a
folder that holds both files.

## Files on the router

| Path | What |
|---|---|
| `/usr/sbin/superwifid` | The service |
| `/usr/sbin/sw` | Command-line tool (symlink to `superwifid`), see [SW_CLI.md](SW_CLI.md) |
| `/etc/init.d/superwifi` | Start, stop, restart, enable at boot |
| `/etc/bago/node.json` | Configuration |
| `/etc/bago/data/` | Your data (cards, subscribers, statistics, the dashboard certificate) |
| `/usr/share/bago/portal/` | The customer portal |

## Configuration

`/etc/bago/node.json` holds what the router needs to start. After editing it, run `/etc/init.d/superwifi restart`.

| Key | Meaning |
|---|---|
| `network.admin_macs` | Devices allowed to reach SSH, LuCI and the dashboard. Add more addresses here. |
| `network.max_sessions` | How many devices may be online at once |
| `network.lan_interface`, `network.lan_subnet` | The LAN the hotspot runs on (detected by the installer) |
| `admin_listen`, `admin_hosts` | Dashboard address (`10.0.0.2:443`) and the names it answers to |

Packages, prices, cards, subscribers and the portal's look are managed from the dashboard, not from this file.

## Troubleshooting

| Problem | What to do |
|---|---|
| `the service did not start` | `logread -e superwifid` shows why. |
| New cards are refused right after a reboot | The router waits until its clock is confirmed by the internet time service (usually a few seconds). `sw status` shows `"clock_synced": true` when ready. Cards already in use keep working. |
| You can't reach the dashboard or SSH | Only the devices in `network.admin_macs` can. Check that your device still uses the same Wi-Fi address, or connect by cable from that device. |
| Customers don't see the sign-in page | Make sure they are on the LAN the installer detected, and that their device opens `http://` pages (the sign-in page appears for any plain web address). |
