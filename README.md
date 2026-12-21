# Glances Monitor

A KDE Plasma 6 widget that shows the live status of a remote machine through
[Glances](https://github.com/nicolargo/glances)' REST API: CPU, memory, swap,
load, file systems, disk I/O, network, sensors, GPU, containers and Glances
AMPs, coloured by Glances' own alert thresholds.

One widget instance watches one server; add it several times for several
machines.

**Links:** [KDE Store](https://store.kde.org/p/2378604/) · [GitHub](https://github.com/Kaylebor/glances-monitor)

![Popup showing CPU, load, RAM, swap, root file system, sensors and an AMP line](docs/popup.png)

## Features

- **Panel view**: monochrome LCD meters by default. Hover for readings and
  click for the full popup. On vertical panels the meters stack.
- **Text mode**: the icon and text take the *worst* alert level Glances
  reports for the shown values (`WARNING` → neutral, `CRITICAL` → negative),
  turn neutral when an AMP is unhealthy, and negative with "offline" when the
  server stops answering.
- **Popup**: compact one-line rows (label · bar · value) per section, with
  per-core CPU bars and an optional link to a dashboard (e.g. the Glances web UI).
- **Configurable sections**: each one can be switched off; sections whose
  Glances plugin the server does not offer are hidden automatically, and only
  enabled sections are fetched.
- **Filters**: comma-separated glob patterns for mount points, disks, network
  interfaces and sensors.
- **AMPs**: the list is fetched from the server so each AMP can be shown or
  hidden; a regular expression decides which results count as healthy, and
  the matched part can be hidden to keep lines short.

## Requirements

- KDE Plasma 6.0 or newer.
- A Glances server running in web server mode with REST API v4 or v5,
  e.g. `glances -w` (needs the `fastapi` and `uvicorn` Python packages).
  The web UI itself is optional: `glances -w --disable-webui` serves only the API.

## Installation

From a checkout:

```sh
./scripts/install.sh
```

or build a `.plasmoid` file and install it via *Add Widgets… → Get New Widgets
→ Install Widget From Local File*:

```sh
./scripts/build.sh   # writes dist/codes.ender.glances-<version>.plasmoid
```

Plasma loads widget code at startup. After upgrading a widget that is already
on a panel, restart the shell through systemd so it is not tied to your
terminal: `systemctl --user restart plasma-plasmashell.service`.

## Configuration

| Page | Setting | Notes |
|---|---|---|
| General | Glances API URL | e.g. `http://192.0.2.10:61208`. A trailing `/api/4` or `/api/5` is accepted and only used as a first guess; the page shows which version the server answers |
| General | Name | empty = the hostname the server reports |
| General | Dashboard link | optional; shown as a button in the popup |
| General | Refresh | 2–60 s (default 5) |
| General | LCD meters | Toggle each meter and use the arrows to change its position |
| General | Text mode | Turn off LCD meters for CPU %, GPU %, RAM used, load, temperature, network rate |
| Sections | Show … | per section, plus per-core CPU bars |
| Sections | Filters | globs, e.g. `/, /srv*` or `enp*, wlan0`; empty shows all |
| AMPs | Show | one checkbox per AMP defined on the server |
| AMPs | Healthy if result matches | regex, e.g. `^(active|ok) `; empty uses the AMP's own process-count limits |
| AMPs | Hide the matched part | drops the matched text from the displayed line |

### Panel meters

In Plasma's panel edit mode, choose **Add Widgets → Glances Monitor**.
The desktop widget and panel widget have independent settings. Under
**Configure → General**, choose CPU, GPU, RAM, swap, space used on `/`,
disk activity and network activity. Missing readings (including unsupported
GPU utilization) are hidden. Percentage bars fill from the bottom.

Disk and network each have two logarithmic bars: read then write, download
then upload. On a horizontal panel, 1 KiB/s lights one segment, 10 KiB/s
two, and 10 MiB/s all five. Any nonzero rate lights at least one segment.
The disk and network filters under **Sections** also apply to these totals,
even with the popup sections off. Disk activity skips loop and RAM devices
and avoids counting NVMe and SD partitions alongside their parent drives.
Select the physical network interface if VPN traffic would be counted twice.

### Asahi GPU activity

Glances GPU utilization takes priority, including a real 0% reading. When
Glances reports no utilization on `localhost`, `127.0.0.1` or `[::1]`, the
widget tries the local Asahi GPU firmware mailbox instead. Use a non-loopback
URL for remote machines: a localhost tunnel looks like a local server.

On a kernel whose `asahi` driver publishes the GPU firmware's statistics
(`/sys/bus/platform/drivers/asahi/*.gpu/gpu_stats`; no released kernel has it
yet), the widget shows real numbers instead: **GPU** is the share of the last
refresh interval the GPU was powered on, with its die temperature, and **GPU
clock** its mean clock while on and the firmware's filtered power in watts. The
LCD meter and the text mode show the percentage; hover for the rest. The power
figure is filtered over about a second.

Without that file:

**GPU Activity** measures receive interrupts per second (IRQ/s), not percent
busy. Frequent small jobs can generate more interrupts than one expensive job.
The five LCD levels correspond to roughly 10, 40, 160, 640 and 2560 IRQ/s.
Hover for the rate or enable GPU under Sections to see it in the popup.
The first reading needs two samples. The helper uses Plasma 5 Support's
executable engine, `/bin/sh` and `awk` to read sysfs, `/proc/uptime` and
`/proc/interrupts` as your user, and with `gpu_stats` `cat` and `od` for the
file and the device tree's clock table. No Glances configuration changes are
needed.

### Glances server notes

- Glances 4.5 rejects requests whose `Host` header is not listed in
  `webui_allowed_hosts` (`[outputs]` in `glances.conf`) when that key is set.
  Include the address or name used in the widget's API URL.
- The widget is not a browser, so `cors_origins` does not affect it; keep CORS
  restricted for the web UI's sake.
- Glances running as an unprivileged user cannot read other users' per-process
  I/O counters; consider `disable_stats=io_counters` under `[processlist]`.
- Glances listens on IPv4 only unless bound otherwise (`0.0.0.0` by default,
  often `--bind 127.0.0.1`). Use an IPv4 address in the API URL, as the default
  `http://127.0.0.1:61208` does: a name such as `localhost` resolves to
  `::1` first, and the widget's Qt HTTP client can keep retrying that refused
  IPv6 address instead of falling back to IPv4.

### Apple Silicon (MacBook Air M1, Asahi Linux)

Tested on a MacBook Air (M1, 2020) running Fedora Linux 45 KDE Plasma Desktop
Edition on an Asahi kernel, with Plasma 6.8 and Glances 4.5.9, watching the
same machine through a user service:

```ini
# ~/.config/systemd/user/glances-web.service
[Unit]
Description=Glances REST API for the Glances Monitor widget
After=network.target

[Service]
ExecStart=/usr/bin/glances -w --bind 127.0.0.1 --port 61208 --disable-autodiscover
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
```

```sh
systemctl --user enable --now glances-web.service
```

What to expect on this hardware:

- **CPU**: Glances reports the CPU as `Apple` with 8 per-core bars; the four
  efficiency and four performance cores are not told apart.
- **Sensors**: there is no CPU or SoC die temperature. Glances exposes
  `Battery Hotspot`, `Charge Regulator Temp`, `Composite` (NVMe),
  `NAND Flash Temperature`, `WiFi/BT Module Temp` and `temp`, plus `Battery`
  as a charge percentage. The panel temperature shows the first temperature
  sensor left by the sensor filter (`Battery Hotspot` when the filter is
  empty); set the filter, e.g. `Composite`, to pick another one. These sensors
  have no warning or critical thresholds, so they never change the status
  colour.
- **GPU**: Glances has no support for the Apple GPU, so the GPU section stays
  empty; the widget falls back to its local Asahi readings (see *Asahi GPU
  activity*). With `gpu_stats` the Air reports its 396-1278 MHz clock states
  and two firmware temperature sensors.
- **Disk I/O**: the internal SSD shows up as `nvme0n1` with eight partitions
  plus `nvme0n2` and `nvme0n3`; a disk filter of `nvme0n1` keeps one line.
- **Network**: Wi-Fi is `wld0` on this setup; filter on it to hide VPN
  interfaces such as `tailscale0`.
- **Memory**: the 8 GB model easily passes 90 % RAM use (94 % in testing),
  which Glances flags as critical, so the status turns red; that is Glances'
  threshold, not a fault in the widget.

## Security

The widget talks plain HTTP(S) to the API URL and **does not support Glances'
`--password` authentication** (Plasma widget settings are stored in plain
text, so a password there would not be kept safely). Expose the Glances API
only on a trusted network or VPN, ideally restricted to the machines running
the widget by a firewall. Glances data includes process lists and command
lines.

## Development

The differences between the Glances 4 and 5 REST APIs live in one file,
`package/contents/ui/Glances.js`; the rest of the widget is written against the
v4 shapes. Tests need only Node:

```sh
node --test tests/*.test.mjs  # detection and v4/v5 normalization, against recorded (anonymised) answers
```

To check against real servers, run one of each from throwaway environments
(nothing is installed globally) and point the live check at them:

```sh
uv venv /tmp/g4 && uv pip install --python /tmp/g4/bin/python 'glances[web]>=4.5,<5'
uv venv /tmp/g5 && uv pip install --python /tmp/g5/bin/python 'glances[web]>=5,<6'
/tmp/g4/bin/glances -w -B 127.0.0.1 -p 61204 &
/tmp/g5/bin/glances -w -B 127.0.0.1 -p 61205 &
node tests/live.mjs http://127.0.0.1:61204 http://127.0.0.1:61205
```

## Limitations

- Plasma 6 only.
- No authentication (see above).
- Texts are wrapped in `i18n()` but no translations exist yet.

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).
