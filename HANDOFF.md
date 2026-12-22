# HANDOFF — Glances Monitor (mercurious fork)

## Mission
KDE Plasma 6 widget showing a Glances server's status, extended in this fork with always-visible LCD panel meters and real Apple GPU readings on Asahi. Done next = reconcile `main` with `origin/main`, then decide whether to offer the work upstream.

## State
- Version 1.4.0 (`package/metadata.json`), branch `main`. No tags or GitHub releases for 1.3/1.4 on the fork (upstream's last release is v1.1.0).
- Fork relationship: `upstream` (Kaylebor/glances-monitor, author Ender Veiga Bueno) is fully contained in `main`; the fork adds LCD meters (1.3.0), local Asahi GPU fallback, request-stall recovery (1.3.1), 127.0.0.1 default URL and `gpu_stats` GPU readout (1.4.0). Nothing offered upstream yet.
- KDE Store page https://store.kde.org/p/2378604/ is the upstream author's listing (linked from README by upstream); it ships upstream releases, not this fork's 1.3/1.4.
- Asahi GPU readout: with `/sys/bus/platform/drivers/asahi/*.gpu/gpu_stats` the widget shows GPU %, die temperature, clock and power. That sysfs file comes from a custom patched Asahi kernel (dpalt series); no released kernel has it. Without it the widget falls back to IRQ/s "GPU Activity".
- Runs on the M1 Max daily driver and the M1 Air against a local Glances (`glances -w`).

## Open problems
1. `main` and `origin/main` have diverged: origin has `aef015c` (127.0.0.1 default + M1 Air docs) and `8bc7f45` (README: Air gpu_stats), pushed from the other laptop; local has `621e75d` (127.0.0.1 default) and `ed46ab7` (1.4.0 gpu_stats). The two "default URL" commits overlap; rebase local onto origin, resolving README/main.xml.
2. GPU readout depends on an unreleased kernel interface; if upstream Asahi lands gpu_stats under another path/format, the reader must follow.
3. Widget not coming up after reboot/updates has recurred (fixed via systemd restart path and API-retry logic, 2026-12-17..21); watch for regressions.

## Next steps
1. Reconcile divergence (open problem 1), push to `origin`.
2. Tag/release 1.4.0 on the fork only if Dave asks.
3. Consider offering LCD meters + stall recovery upstream as a PR (Asahi-specific GPU parts may not suit upstream).

## Environment
- Install: `./scripts/install.sh`; package: `./scripts/build.sh` → `dist/codes.ender.glances-<version>.plasmoid`.
- Tests: `node --test tests/*.test.mjs` (Node 24); live check `node tests/live.mjs <url…>`.
- Restart shell: `systemctl --user restart plasma-plasmashell.service`.
- Glances 4 and 5 APIs both supported; version is auto-detected.

## Pointers
- README.md — features, config table, Asahi GPU section, Glances server notes, M1 hardware notes.
- CHANGELOG.md — per-version changes.
