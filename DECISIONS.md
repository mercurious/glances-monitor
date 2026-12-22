# DECISIONS — Glances Monitor (fork)

- 2026-12-16 — Fork Kaylebor/glances-monitor as mercurious/glances-monitor and push there instead of to upstream — no write access upstream; changes are Asahi/panel-specific
- 2026-12-16 — Panel shows monochrome LCD meters by default, styled like the AI Limits widget, each toggleable and reorderable — match the existing panel look and stay always visible (CHANGELOG 1.3.0)
- 2026-12-16 — Keep upstream's applet id `codes.ender.glances` — installs and settings stay compatible with upstream
- 2026-12-16 — On Asahi fall back to local GPU IRQ/s when Glances reports no GPU on a loopback URL — Glances has no Apple GPU support (README § Asahi GPU activity)
- 2026-12-17 — Restart plasmashell through systemd after install, not `plasmashell --replace` — a terminal-tied shell died when the session ended
- 2026-12-18 — Cancel stalled requests and retry API detection rather than staying offline — widgets stayed offline after reboots/updates
- 2026-12-20 — Default API URL 127.0.0.1, not localhost — avoid IPv6/name-resolution misses against a local Glances
- 2026-12-20 — Prefer `gpu_stats` sysfs (powered-on share, clock, power, temp) over IRQ/s when present — real utilisation; the file exists only on a custom patched kernel, so the IRQ fallback stays (CHANGELOG 1.4.0)
