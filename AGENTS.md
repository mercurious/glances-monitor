# AGENTS.md — Glances Monitor (fork)

Memory: read HANDOFF.md first; record decisions in DECISIONS.md; update both and commit before ending a session (see ~/AGENTS.md § MEMORY).

- Public fork: `origin` = mercurious/glances-monitor (push here, as mercurious), `upstream` = Kaylebor/glances-monitor (original author; read-only for us).
- Keep the applet id `codes.ender.glances`; bump `package/metadata.json` Version with a CHANGELOG entry for user-visible changes.
- Test: `node --test tests/*.test.mjs`. After installing, restart the shell via `systemctl --user restart plasma-plasmashell.service` (never `plasmashell --replace` from a terminal: it dies with the session).
- Public repo: no private, device-secret or unannounced material in any file.
