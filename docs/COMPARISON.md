# SuperWiFi compared with openNDS, CoovaChilli and WiFiDog

All four put a sign-in page in front of a network. They differ in how much of a hotspot *business* they give you.

## The short version

- **openNDS** is a flexible, actively maintained captive portal for OpenWrt. It lets a device through after a click,
  a script or an external authentication service (its "FAS"), and can apply per-client rate and quota limits.
  Cards, accounts, billing, reports and a management interface are yours to build.
- **CoovaChilli** is an access controller built around **RADIUS**. With a RADIUS server, a database and a portal web server
  (often a separate machine, plus tools such as a RADIUS web front-end) it can do accounts, vouchers, quotas and speed limits.
  You assemble and maintain that stack.
- **WiFiDog** is a gateway that asks a central **authentication server** on every sign-in and sends it regular heartbeats.
  The gateway itself has no cards, limits or dashboard. The OpenWrt wiki lists it as defunct.
- **SuperWiFi** is the whole product on the router: cards, subscribers, limits, schedules, live control, statistics, finance,
  card printing and a dashboard, installed with one command. A cloud link is optional and only adds remote management.

## What happens when the internet goes down

| | Sign-ins | Cards in use |
|---|---|---|
| **SuperWiFi** | Keep working: every decision is made on the router | Keep counting, limits still apply |
| openNDS | Keep working for local methods; stop if you rely on a remote FAS | Keep working |
| CoovaChilli | Stop if the RADIUS server is remote | Depend on the RADIUS server |
| WiFiDog | Stop: the auth server must answer | Depends on the auth server |

## Running a hotspot business

| Task | SuperWiFi | With the others |
|---|---|---|
| Sell prepaid cards | Create a batch from a package, design the card, print A4 sheets | Generate codes with scripts or a RADIUS tool, design and print elsewhere |
| Stop card sharing | Each card locks to the first device | Extra scripting or RADIUS rules |
| Monthly subscribers | Accounts with several devices and a primary device | RADIUS users (CoovaChilli), auth server users (WiFiDog), not built in (openNDS) |
| Opening hours | Weekly schedule per package | Not built in |
| See who is online, kick, block | Dashboard, one tap | Command line (`ndsctl`, `chilli_query`) or the auth server |
| Know what you earned | Income, expenses, fixed costs, net profit, per-batch profit | Not built in |
| Give staff access | Owner, operator and viewer accounts | Not built in on the router |
| Manage from your phone | Mobile-first dashboard, installable as an app | Not built in |

## Reliability details

- Usage is measured every 10 seconds and access closes on time when the data, validity or schedule runs out.
- A crash or power cut can lose at most a minute of counting, always in the customer's favour; nobody is charged twice.
- After a restart or an upgrade, customers who were online are let back in automatically.
- Routers without a battery-backed clock wait for confirmed time before starting new cards, so validity periods are never wrong.
- Writes to the router's flash storage are batched to protect it.

## Sources

- openNDS documentation: <https://opennds.readthedocs.io/>
- CoovaChilli: <https://github.com/coova/coova-chilli>
- WiFiDog on the OpenWrt wiki: <https://openwrt.org/docs/guide-user/services/captive-portal/wireless.hotspot.wifidog>

The comparison describes what each project offers out of the box, as documented by each project. Any of them can be
extended with enough extra software; SuperWiFi's point is that you don't have to.
