# The `sw` command-line tool

`sw` talks to the SuperWiFi service on the router. Run it over SSH as `root`. It only works on the router itself:
it uses a private local channel that nothing on the network can reach.

```text
sw [status]                              show the service state (default)
sw setup                                 start the hotspot on a newly installed router
sw setup --link CODE                     join a network of the cloud, with a code from the remote dashboard
sw setup off                             give every device internet without a card, keep the data
sw doctor                                check everything SuperWiFi depends on
sw doctor fix                            repair, asking before the router's own settings are changed
sw init "<network name>" [time_zone] [currency]
sw admins set <username> [owner|operator|viewer]
sw reload        (or: sw r)              re-check every online customer now
sw flush                                 save usage counters to storage now
sw backup [on | off]                     daily backup of the database on the router (off at first)
sw sync                                  sync with the cloud now
```

Add `--json` to any command for JSON output. A non-zero exit code means it failed.

## `sw status`

```sh
sw status --json
```

```json
{"engine":{"ready":true,"clock_synced":true,"active_sessions":18,"max_sessions":100,
  "last_flush":"2026-12-19T21:48:32+02:00","entity":"Sunrise WiFi"},"sync":{"mode":"offline"}}
```

| Field | Meaning |
|---|---|
| `ready` | The service is up and accepting sign-ins |
| `clock_synced` | The router's time is confirmed. Until it is, new cards are refused (cards in use keep working). |
| `active_sessions` / `max_sessions` | Devices online now / the most allowed at once |
| `last_flush` | Last time usage was saved to storage |
| `entity` | Your network name |
| `sync.mode` | `offline` for a router managed only locally, or the state of the cloud link |

Pretty and filtered output on OpenWrt:

```sh
sw status --json | jsonfilter -e '@.engine.active_sessions'
```

## `sw doctor`

Checks the system packages, SuperWiFi's own files, DNS and DHCP, the router's firewall settings and the addresses. It also works
when the service is down. What belongs to SuperWiFi is repaired automatically within a minute, for example a removed package
or a changed firewall rule. A line marked `needs your yes` is about the router's own settings: `sw doctor fix` explains each one
and asks before it changes it.

## `sw init`

Creates your network the first time (`sw setup` does this for you).

```sh
sw init "Sunrise WiFi" Africa/Cairo EGP
```

- `time_zone` is an IANA name such as `Africa/Cairo`, `Asia/Riyadh`, `Europe/London`.
- `currency` is a three-letter code such as `EGP`, `SAR`, `USD`.

On a router linked to a cloud account the network comes from the cloud and `sw init` is refused.

## `sw admins set`

Creates a dashboard account, or **resets the password** of an existing one. The password is read from the keyboard
(8 to 72 characters) and is never shown or stored in your shell history.

```sh
sw admins set sara operator
password: ********
```

Roles:

| Role | Can |
|---|---|
| `owner` | everything, including finance entries, dashboard accounts and settings |
| `operator` | daily work: packages, cards, subscribers, disconnect and block devices |
| `viewer` | look only |

Forgot the owner password? SSH into the router and run `sw admins set <your-username> owner` again with a new password.
Every open dashboard session of that account is signed out.

From a script:

```sh
printf '%s\n' 'a-long-password' | sw admins set owner owner
```

## `sw reload`

Re-checks every online device against its card or account right away: useful after you changed a package, blocked someone
or edited a subscriber from another place. The dashboard does this automatically for its own changes.

## `sw flush`

Writes the in-memory usage counters to storage immediately. The service already does this every minute and on a clean stop;
use it before pulling the power cable.

## `sw sync`

For routers linked to a cloud account: send pending changes and fetch new ones now instead of waiting for the
next cycle. On an offline router it does nothing.

## Service control

`sw` does not start or stop the service; OpenWrt's service manager does:

```sh
/etc/init.d/superwifi status
/etc/init.d/superwifi restart
/etc/init.d/superwifi stop
logread -e superwifid          # service log
logread -f -e superwifid       # follow it live
```
