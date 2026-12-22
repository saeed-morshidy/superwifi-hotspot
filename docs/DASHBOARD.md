# Opening the dashboard

The dashboard works in two modes, and you can switch between them at any time from **Settings → Connection mode**.
A small badge in the top bar always shows which one you are using: **Local** or **FAS**.

| | Local | FAS (remote) |
|---|---|---|
| Where you are | On the router's network | Anywhere with internet |
| Address | `https://10.0.0.2` or `https://admin.superwifi.lan` | The SuperWiFi cloud dashboard |
| Sign in with | A dashboard account on the router | Your SuperWiFi cloud account (email and password) |
| Needs internet | No | Yes |
| Several networks | One router | Switch between all your networks |
| Numbers | Live from the router | From the cloud, at most about 30 seconds behind |

## Local mode

1. Connect the device you installed from to the router (Wi-Fi or cable).
   Only devices listed in `network.admin_macs` of `/etc/bago/node.json` can open it; see [Adding devices](#adding-devices).
2. Open **https://10.0.0.2** (or **https://admin.superwifi.lan**).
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

### Forgot the password

SSH into the router and run `sw admins set <username> owner`; it sets a new password for an existing account.

## FAS (remote) mode

FAS mode lets you manage your network from anywhere, and manage several networks from one place. It is available for routers
linked to a SuperWiFi cloud account. Contact us to link yours; a router installed with the one-line installer starts as a
local-only router and keeps working that way.

How it works:

1. Open the SuperWiFi cloud dashboard address you received.
2. **Smart entry:** if you are on your router's network, the page sends you straight to Local mode, which is the fastest.
   Anywhere else it opens FAS mode.
3. Sign in with your cloud account email and password.
4. Pick the network you want to manage. **FAS · switch network** in the top bar brings you back to the list.

Everything you do in FAS mode (cards, packages, subscribers, blocks, settings) reaches the router within seconds. Your
customers never depend on this link: sign-ins are always decided on the router, so they keep working if the internet or the
cloud is down, and the router catches up when the link returns.

**Looking after a router you are not near.** Under *Settings → Router status*, an owner can update the router, restart the
service, or check and repair it, and sees how each request ended. A new version that does not work goes back to the old one
by itself. A router that is off gets the request when it returns, within a day. This needs v11.3 or later on the router.

### Switching modes

- **Settings → Connection mode → Switch to Local / Switch to FAS.**
- Add `?mode=local` or `?mode=fas` to the cloud dashboard address to skip the automatic choice.
- To switch from Local to FAS on a device for the first time, open the FAS dashboard once from that device; after that the
  switch is one tap in Settings.

## Languages

**Settings → Language**: Arabic (right to left) or English. The choice is saved on each device.

<img src="../screenshots/dashboard-home-arabic.png" width="260"> <img src="../screenshots/settings.png" width="260">
