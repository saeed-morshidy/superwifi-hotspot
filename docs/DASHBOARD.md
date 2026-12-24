# Opening the dashboard

There are two ways in. The sign-in page has a toggle between them when your network can use both, and says when to use each. You
can also switch later from **Settings → Connection mode**. The icon in the top bar shows which one you are in.

| | Local | Remote |
|---|---|---|
| Where you are | On the router's network | Anywhere with internet |
| Address | `https://10.10.10.10` or `https://admin.superwifi.lan` | https://superwifi.pages.dev |
| Sign in with | A username on the router | Your SuperWiFi cloud account (email) |
| Needs internet | No | Yes |
| Several networks | One router | All your networks |
| Numbers | Live from the router | Up to a minute behind; the page shows when the router last reported |

A router without a cloud account shows only the local way. Up to v11.6 the router's own page also had a third way, *Cloud*: use
Remote instead, with the same account.

## Local mode

1. Connect the device you installed from to the router (Wi-Fi or cable).
   Only devices listed in `network.admin_macs` of `/etc/bago/node.json` can open it; see [Adding devices](#adding-devices).
2. Open **https://10.10.10.10** (or **https://admin.superwifi.lan**).
3. The browser warns that the connection is not private. That is expected: the router created its own certificate when it was
   installed. Choose **Advanced → Proceed** once.
   To check it is really your router, compare the fingerprint in the browser with the one in the router log:
   ```sh
   logread -e superwifid | grep certificate
   ```
4. Sign in with the owner account you created during installation.

<img src="../screenshots/dashboard-login.png" width="260"> <img src="../screenshots/dashboard-home.png" width="260">

### Install it as an app

In **Settings → App** you can add the dashboard to your phone's home screen. Browsers only allow this once they trust the
router's certificate, so the page walks you through installing the certificate first. This is optional: the dashboard works
the same in a normal browser tab.

### Saving the password

Your browser can save and fill the dashboard's password. On the router's own address, browsers do this only after its certificate
is installed on the device. When it is missing, the sign-in page says so and shows the steps.

### Adding devices

Management access (dashboard, SSH and LuCI) is limited to known devices. To allow another phone or laptop:

1. Find its Wi-Fi address (MAC), for example in its Wi-Fi settings, with private / random address turned **off** for this network.
2. Add it to `network.admin_macs` in `/etc/bago/node.json`:
   ```json
   "admin_macs": ["aa:bb:cc:dd:ee:01", "aa:bb:cc:dd:ee:02"]
   ```
3. `/etc/init.d/superwifi restart`

Then create an account for that person in **Settings → Admins** (or with `sw admins set`, see [SW_CLI.md](SW_CLI.md)), choosing
owner, operator or viewer.

### Changing the Wi-Fi

**Settings → Wi-Fi**, for owners, and only while you are on the router's own network. The Wi-Fi restarts for some seconds after a
change. Join it again if you changed its name or password, open the page and choose **Yes, keep them**. Without your answer the old
settings come back after 3 minutes.

### The address

The dashboard is at **https://10.10.10.10**. Before v11.5 it was `10.0.0.2`, which many access points use too. That address still
works while no other device on your network has it: the router looks for one every minute, leaves the address to it, and
`sw doctor` says so. If the dashboard is on your phone's home screen from `10.0.0.2`, add it again from the new address.

### Daily backup

**Settings → Router status → Daily backup** keeps a copy of the database on the router, or run `sw backup on`. It is off at first.
Turn it on if your router has no cloud account: it is then the only copy of your cards if a power cut damages the database. With a
cloud account the router gets its cards, subscribers and usage back from the cloud by itself. Its own dashboard accounts and card
designs come back only from a backup.

### Forgot the password

SSH into the router and run `sw admins set <username> owner`; it sets a new password for an existing account.

## Subscribers with several devices

Each device of a subscriber has the full speed for itself. Turn on **One speed for all devices** beside the speed to have them share
it: a device that is alone gets all of it, and several that download at once get equal parts. A change works at once, without a new
sign-in. This needs v11.11 or later on the router.

A subscriber's page can also write their details as a message to copy or share. With a phone number on the account (v11.12 or later)
the message opens in their WhatsApp chat, ready to send. Turn on the password switch to put the password in it. The copy is kept
encrypted, only owners and operators can open it, and each time is recorded. A password set before v11.12 cannot be shown until you
change it.

## Remote mode

With a cloud account you manage your network from anywhere, and several networks from one place. This is available for routers
linked to a SuperWiFi cloud account. Contact us to link yours; a router installed with the one-line installer starts as a
local-only router and keeps working that way.

How it works:

1. Open **https://superwifi.pages.dev**.
2. If you are on your router's network, the page sends you straight to the router's own dashboard, which is the fastest.
   Anywhere else it stays on Remote.
3. Sign in with your cloud account email and password.
4. Pick the network you want to manage. The sign next to the network's name brings you back to the list, which has a search.

Everything you do there (cards, packages, subscribers, blocks, settings) reaches the router within seconds. Your
customers never depend on this link: sign-ins are always decided on the router, so they keep working if the internet or the
cloud is down, and the router catches up when the link returns.

**Looking after a router you are not near.** Under *Settings → Router status*, an owner can update the router, restart the
service, or check and repair it, and sees how each request ended. A new version that does not work goes back to the old one
by itself. A router that is off gets the request when it returns, within a day. This needs v11.3 or later on the router.

**Loading the data again.** If something on the router is missing or wrong, *Settings → Router status → Load the data again* makes it
take its cards, subscribers, packages and settings from the cloud again. Usage stays as it is and nobody is disconnected. This needs
v11.10 or later on the router.

**Installing or replacing a router.** Under *Settings → Install the router*, an owner gets one command that sets up a new router for
the network, or puts it in the place of the old one. See [INSTALL.md](INSTALL.md#a-router-for-a-network-of-the-cloud).

### Switching modes

- Use the toggle on the sign-in page, or **Settings → Connection mode**.
- Add `?mode=local` or `?mode=fas` to the remote dashboard's address to skip the automatic choice.
- From v11.7, a router linked to a cloud account shows **Remote** on its own page by itself.

## Languages

**Settings → Language**: Arabic (right to left) or English. The choice is saved on each device.

<img src="../screenshots/dashboard-home-arabic.png" width="260"> <img src="../screenshots/settings.png" width="260">
