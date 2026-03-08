# 📺 openwrt-tv-remote

A web-based TV remote hosted on your OpenWrt router. No cloud, no PC required.

> ⚠️ **Currently supports Sony Bravia only.**
> For other brands see [Adapting to another brand](#adapting-to-another-brand).

---

## Architecture

```
[Phone] ──HTTP──► [OpenWrt Router] ──IRCC/REST──► [Sony Bravia TV]
                        │
                    WOL (UDP) ──────────────────► [TV on standby]
```

---

## Requirements

- Router running **OpenWrt** (tested on GL-iNet GL-MT3000)
- **Sony Bravia** TV with the following settings enabled:
  - `Settings → Network → Remote device settings` → **ON**
  - `Settings → Network → Remote start (WOL)` → **ON**
  - `Settings → Network → Pre-Shared Key` → set a key (e.g. `1234`)

---

## Setup

### 1 — Edit `config.js`

This is the **only file you need to modify**:

```javascript
const CONFIG = {
  tv_ip:        '192.168.1.100',     // Your TV's IP address
  psk:          '1234',              // Pre-Shared Key set on the TV
  tv_mac:       'AA:BB:CC:DD:EE:FF', // Your TV's MAC address
  router_ip:    '192.168.1.1',       // Your router's IP address
  broadcast_ip: '192.168.1.255',     // Same as router_ip but with .255 at the end
};
```

> On Sony: `Settings → Network → Network status` to find the TV's IP and MAC.

### 2 — Run the setup script

```bash
bash setup-router.sh
```

It will ask for your router's SSH password (same as the web panel) and handle everything automatically.

### 3 — Open on your phone

```
http://<router_ip>/tv-remote.html
```

💡 Save it as a home screen shortcut for easy access.

---

## Updating

If you change any file, just re-run:

```bash
bash setup-router.sh
```

---

## Adapting to another brand

Only modify the `sendCmd` and `sendPower` functions in `tv-remote.html`. Everything else (config, setup script, WOL) stays the same.

| Brand | Protocol |
|---|---|
| **Sony Bravia** | IRCC + REST API ✅ |
| Samsung | WebSocket (port 8001/8002) |
| LG | SSAP (port 3000) |
| Philips | JointSpace REST API |

Ask an AI: *"I have this repo. What is the minimum change I need in `tv-remote.html` to make it work with a [brand] [model] TV?"*

---

## Troubleshooting

**Buttons not responding** — Check that the TV is on the same network and that the PSK in `config.js` is correct.

**WOL not turning on the TV** — Make sure "Remote start" is enabled in the TV settings.

**Page not loading** — Re-run `bash setup-router.sh`.

---

## IRCC Command Reference — Sony Bravia (RM-J1100)

<details>
<summary>View full table</summary>

| Function | IRCC Code |
|---|---|
| Power Off | `AAAAAQAAAAEAAAAvAw==` |
| Power On | `AAAAAQAAAAEAAAAuAw==` |
| Volume + | `AAAAAQAAAAEAAAASAw==` |
| Volume - | `AAAAAQAAAAEAAAATAw==` |
| Mute | `AAAAAQAAAAEAAAAUAw==` |
| Channel ▲ | `AAAAAQAAAAEAAAAQAw==` |
| Channel ▼ | `AAAAAQAAAAEAAAARAw==` |
| Up | `AAAAAQAAAAEAAAB0Aw==` |
| Down | `AAAAAQAAAAEAAAB1Aw==` |
| Left | `AAAAAQAAAAEAAAA0Aw==` |
| Right | `AAAAAQAAAAEAAAAzAw==` |
| OK | `AAAAAQAAAAEAAABlAw==` |
| Home | `AAAAAQAAAAEAAABgAw==` |
| Back | `AAAAAgAAAJcAAAAjAw==` |
| Input | `AAAAAQAAAAEAAAAlAw==` |

> To get the full command list for your specific model:
> ```bash
> curl -X POST http://<tv_ip>/sony/system \
>   -H "Content-Type: application/json" \
>   -H "X-Auth-PSK: <psk>" \
>   -d '{"method":"getRemoteControllerInfo","id":1,"params":[],"version":"1.0"}'
> ```

</details>
