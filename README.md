<div align="center">

# SuperWiFi

**A complete WiFi hotspot business on a single OpenWrt router.**
Prepaid cards, subscriber accounts, per-user speed and data limits, live monitoring,
statistics and finance, printable card designs, and a beautiful mobile-first dashboard.
Everything runs on the router, so your customers stay online even when the internet or the cloud is down.

[Install](#install-in-one-line) · [Features](#features) · [Comparison](#how-it-compares) · [sw CLI](docs/SW_CLI.md) · [Dashboard access](docs/DASHBOARD.md) · [Releases](https://github.com/saeed-morshidy/superwifi-hotspot/releases)

<img src="screenshots/hero.png" alt="SuperWiFi dashboard" width="900">

</div>

---

## Install in one line

SSH into your OpenWrt router **from the device you will manage it with** (phone or laptop on the LAN), then run:

```sh
wget -qO- https://raw.githubusercontent.com/saeed-morshidy/superwifi-hotspot/main/install.sh | sh
```

The installer picks the right build for your router, verifies its checksum and installs the program. Your network does not
change. When you are ready, start the hotspot:

```sh
sw setup
```

It asks for your network name and a dashboard owner. When it finishes, open **https://10.10.10.10** from the same device.

> [!IMPORTANT]
> After `sw setup`, SuperWiFi turns your LAN into a hotspot: every device on it must sign in with a card or a subscriber account before it
> can browse. Management (SSH, LuCI, the dashboard) stays open only to the device you ran the setup from.
> Read [docs/INSTALL.md](docs/INSTALL.md) before installing on a router that already serves people.

| | |
|---|---|
| **Routers** | OpenWrt 25.12 (tested), ARMv7, ARM64 or x86_64, 128 MB RAM or more |
| **Builds** | `superwifi-linux-armv7`, `superwifi-linux-arm64`, `superwifi-linux-x86_64` on the [Releases](https://github.com/saeed-morshidy/superwifi-hotspot/releases) page |
| **Not yet** | 32-bit MIPS routers |

---

## Features

### For your customers
- **Sign in with a card code** in seconds, or with a **username and password** for monthly subscribers.
- **Captive portal opens by itself** on phones and laptops, in Arabic or English, right-to-left aware.
- **One-tap return:** a device that was already signed in gets back online without typing the code again.
- **Their own page:** remaining data, time left, speed, connected devices.

### For you, the network owner
- **Prepaid cards.** Create up to 1,000 cards at once from a package (data, validity, speed, price), with 4 to 16 digit codes.
  Each card locks to the first device that uses it, so codes cannot be shared.
- **Card designer and printing.** Drag the parts of the card, pick colours, frames and a background photo, choose
  10 to 50 cards per A4 sheet, then print straight from the browser or share the cards as a PDF.
- **Subscribers.** Accounts with several devices, a primary device, their own speed and data balance.
- **Packages** with data quota, validity, download and upload speed, price, and a **weekly schedule**
  (for example, open only from 8 AM to midnight).
- **Live view.** Who is online right now, with which card or account, current speed and usage. Disconnect anyone in one tap.
- **Blocking.** Block a device or a subscriber, forever or for a set time, with a reason.
- **Statistics.** Usage, users, sign-ins, busiest day, daily charts, compared with the previous period.
- **Finance.** Income from cards and subscribers, expenses (printing, hardware, repairs, fixed monthly costs), and **net profit**.
  Each card batch shows its own income, cost and profit.
- **Archive, never lose history.** Old packages and batches are archived, not deleted, and stay in your reports.
- **Themes.** Pick the look of the sign-in page from pictures, light or dark; the dashboard follows it.
- **Wi-Fi settings.** Name, password, 2.4 and 5 GHz, channel, width, power and country. If the new settings do not work for you,
  the old ones come back by themselves after 3 minutes.
- **Team roles.** Owner, operator and viewer accounts.
- **Arabic and English** dashboard, switchable at any time. Installable on your phone's home screen like an app.
- **Local or remote.** Manage the network from the LAN at `https://10.10.10.10`, or from anywhere when
  the network is linked to a SuperWiFi cloud account. See [docs/DASHBOARD.md](docs/DASHBOARD.md).

### Under the hood
- **Every decision is made on the router.** Sign-ins never wait for the internet or a server. If the cloud link drops,
  everything keeps working and syncs later.
- **Precise accounting.** Usage is measured every 10 seconds; access closes on time when the data runs out, the card
  expires, or the schedule closes. A crash or power cut can never charge a customer twice.
- **Restart-proof.** Customers who were online are let back in automatically after a reboot or an update.
- **Kernel-level speed limits** for every user, upload and download, with no slow user-space proxy.
- **Flash friendly.** Hot counters live in memory and are written in batches, to protect the router's storage.
- **Repairs itself.** A removed package, a changed firewall rule or a damaged database is noticed and put right, and
  `sw doctor` explains anything that needs you.
- **Clock safety.** Routers without a battery-backed clock refuse to start new cards until the time is confirmed, so validity
  periods are always right.
- **Security by default.** HTTPS dashboard with a per-router certificate, hashed passwords, CSRF and DNS-rebinding protection,
  sign-in rate limits, guests locked out of the router's management ports, IPv6 bypass blocked on the guest network.

---

## How it compares

How SuperWiFi stacks up against the best-known open-source captive portals, out of the box on one router:

| | **SuperWiFi** | openNDS | CoovaChilli | WiFiDog |
|---|:---:|:---:|:---:|:---:|
| Works with no extra server | ✅ | ✅ | ❌ needs RADIUS + a portal web server | ❌ needs an auth server |
| Sign-ins keep working when the internet is down | ✅ decided on the router | ⚠️ unless an external FAS is used | ⚠️ only with a RADIUS server on the router | ❌ |
| Prepaid cards: generate, print, track | ✅ | ⚠️ sample voucher theme (text file) | ⚠️ third-party RADIUS tools | ❌ |
| Cards locked to one device | ✅ | ⚠️ scripting | ⚠️ RADIUS config | ❌ |
| Subscriber accounts with several devices | ✅ | ❌ | ⚠️ RADIUS | ⚠️ auth server |
| Data quota and validity per user | ✅ | ✅ | ✅ RADIUS attributes | ⚠️ auth server |
| Download and upload speed per user | ✅ | ✅ | ✅ RADIUS attributes | ❌ |
| Weekly opening schedules | ✅ | ❌ | ❌ | ❌ |
| Admin dashboard | ✅ built-in, mobile-first | ❌ CLI (ndsctl) | ❌ third-party | ⚠️ separate server |
| Live sessions, disconnect, block | ✅ one tap | ⚠️ CLI | ⚠️ CLI | ⚠️ auth server |
| Statistics with charts | ✅ | ❌ | ❌ | ⚠️ auth server |
| Income, expenses and profit | ✅ | ❌ | ❌ | ❌ |
| Card designer and A4 printing | ✅ | ❌ | ❌ | ❌ |
| Team roles (owner, operator, viewer) | ✅ | ❌ | ❌ | ⚠️ |
| Remote management from anywhere | ✅ optional cloud account | ⚠️ build your own FAS | ⚠️ your RADIUS backend | ✅ central server |
| Arabic and English, right-to-left | ✅ dashboard and portal | ⚠️ edit the templates | ⚠️ edit the templates | ⚠️ edit the templates |
| Actively developed | ✅ | ✅ | ⚠️ slow | ❌ marked defunct on the OpenWrt wiki |

✅ built in · ⚠️ possible with extra components, scripts or configuration · ❌ not available

openNDS, CoovaChilli and WiFiDog are solid building blocks: they control who may pass, and leave cards, accounts,
billing, reports and dashboards to other software you have to find, host and connect. SuperWiFi is the whole product in one
install. More detail in [docs/COMPARISON.md](docs/COMPARISON.md).

---

## Screenshots

| Home | Cards | Packages | Create cards |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/dashboard-home.png" width="200"> | <img src="screenshots/cards-batches.png" width="200"> | <img src="screenshots/cards-packages.png" width="200"> | <img src="screenshots/cards-create.png" width="200"> |
| **Subscribers** | **Online now** | **Usage** | **Users** |
| <img src="screenshots/subscribers.png" width="200"> | <img src="screenshots/online-now.png" width="200"> | <img src="screenshots/stats-usage.png" width="200"> | <img src="screenshots/stats-users.png" width="200"> |
| **Finance** | **Card designer** | **Settings** | **Arabic** |
| <img src="screenshots/stats-finance.png" width="200"> | <img src="screenshots/card-designer.png" width="200"> | <img src="screenshots/settings.png" width="200"> | <img src="screenshots/dashboard-home-arabic.png" width="200"> |
| **Dashboard sign-in** | **Customer portal** | | |
| <img src="screenshots/dashboard-login.png" width="200"> | <img src="screenshots/portal-sign-in.png" width="200"> | | |

Screenshots use demo data.

---

## Documentation

- [Installation, upgrade and removal](docs/INSTALL.md)
- [The `sw` command-line tool](docs/SW_CLI.md)
- [Opening the dashboard: local, cloud and remote](docs/DASHBOARD.md)
- [Detailed comparison](docs/COMPARISON.md)

## Quick commands

```sh
sw status                       # is it running, how many online, is the clock trusted
sw admins set <username> owner   # add a dashboard owner, or reset a forgotten password
/etc/init.d/superwifi restart   # restart the service
```

## License

The builds in this repository are free to install and use on your own routers. The source code is not published.
All rights reserved.
