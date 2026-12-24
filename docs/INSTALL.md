# Installation

## Before you start

- A router running **OpenWrt 25.12** with an **ARMv7, ARM64 or x86_64** CPU and **128 MB RAM** or more.
  Run `uname -m` on the router: `armv7l`, `aarch64` and `x86_64` are supported. MIPS is not supported yet.
- Internet on the router's WAN port (the installer downloads a few OpenWrt packages and the SuperWiFi build).
- SSH access to the router **from the phone or laptop you will manage it with**, connected to the router's LAN
  (Wi-Fi or cable).

## 1. Install

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh
```

This downloads the build for your CPU, verifies its SHA-256 checksum, and installs the program with the OpenWrt packages it
needs (`tc-full`, `ip-full`, `conntrack`, `kmod-ifb`, `kmod-sched-core`, `kmod-sched`). **Your network keeps working exactly
as before**: no address, Wi-Fi, firewall or web server setting is changed, and nobody has to sign in yet.

## 2. Set up

```sh
sw setup
```

It shows the network it found and the device you are connected from, asks for your **network name** and a **dashboard owner**
(username and password, 8 characters or more), and starts the hotspot after you say yes.

> [!WARNING]
> From then on, every device on the LAN has to sign in through the portal before it can browse, including your own.
> Only the device you ran the setup from can reach the router's management (SSH, LuCI, the dashboard).
> Keep that device's Wi-Fi address fixed for this network: turn off "private / random Wi-Fi address" for it.

When it finishes, open **https://10.10.10.10** (or https://admin.superwifi.lan) from the same device. The browser warns about the
certificate the first time: the router made its own certificate, so accept it once. See [DASHBOARD.md](DASHBOARD.md). LuCI
stays where it was.

If the hotspot cannot start, the setup is taken back and the router is as it was before.

### Without questions

```sh
echo 'a-long-password' | sw setup --yes --name "Sunrise WiFi" --admin-user owner --admin-mac aa:bb:cc:dd:ee:ff
```

`--admin-mac` is needed when you run it from a device the router cannot see on its LAN (for example over the WAN port).

### A router for a network of the cloud

With a SuperWiFi cloud account there is nothing to type on the router. In the remote dashboard (https://superwifi.pages.dev) open
**Settings → Install the router**, write the router's address on its network, and choose an account for the router's own page. You get
one command that installs SuperWiFi and joins the router to your network. Run it from CMD or Terminal on a computer connected to
the router, or paste its second form into an SSH session (PuTTY). The page says when the router is connected.

The command holds a code that lasts two hours. It can be run again when the installation breaks off. This needs v11.8 or later.

> [!WARNING]
> A network has one router. When you run the command on a second one, the first loses its link to the cloud, and your cards,
> subscribers and usage come down to the new one.

### Turn it off for a while

`sw setup off` gives every device internet without a card. Your settings and data stay, and `sw setup` turns the hotspot on again.

## Upgrade

Run `sw update apply`, or the install command again. Your configuration, cards, subscribers, statistics and dashboard accounts are kept, and
customers who were online are let back in automatically after the restart.

To install a specific version:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | SW_VERSION=v11.2 sh
```

## Uninstall

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh -s -- --uninstall
```

This stops the service and removes its files, its network rules and the dashboard address. Your data stays in `/etc/bago` so a later install picks it up again. To delete the data as well:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh -s -- --uninstall --purge
```

## Manual install

Download `superwifi-linux-<cpu>.tar.gz` and `SHA256SUMS` from the [Releases](https://github.com/saeed-morshidy/superwifi-hotspot/releases)
page, check the file with `sha256sum -c`, copy it to the router, and run there:

```sh
tar -xzf superwifi-linux-<cpu>.tar.gz -C /tmp && /tmp/superwifi/bin/superwifid install superwifi-linux-<cpu>.tar.gz
```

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
| `network.lan_interface`, `network.lan_subnet` | The LAN the hotspot runs on (detected by the setup) |
| `admin_listen`, `admin_hosts` | Dashboard address (`10.10.10.10:443`) and the names it answers to |

Packages, prices, cards, subscribers and the portal's look are managed from the dashboard, not from this file.

## Troubleshooting

| Problem | What to do |
|---|---|
| Anything that looks wrong | `sw doctor` checks everything SuperWiFi depends on. It repairs its own parts by itself, and `sw doctor fix` asks before it changes the router's settings. |
| The service does not start | `logread -e superwifid` shows why. |
| New cards are refused right after a reboot | The router waits until its clock is confirmed by the internet time service (usually a few seconds). `sw status` shows `"clock_synced": true` when ready. Cards already in use keep working. |
| You can't reach the dashboard or SSH | Only the devices in `network.admin_macs` can. Check that your device still uses the same Wi-Fi address, or connect by cable from that device. |
| Customers don't see the sign-in page | Make sure they are on the LAN the setup detected, and that their device opens `http://` pages (the sign-in page appears for any plain web address). |
