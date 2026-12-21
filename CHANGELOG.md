# Changelog

## 1.4.0

- On Asahi kernels whose GPU driver publishes `gpu_stats`, the local GPU shows
  as a percentage (the share of the time it was powered on) with its die
  temperature, clock and power, in place of the interrupt rate. Other kernels
  keep **GPU Activity**.

## 1.3.1

- The widget cancels stalled requests and retries API detection automatically
  when Glances is unavailable at login or stops responding.
- The default API URL is `http://127.0.0.1:61208`. With `localhost`, Plasma
  could stay on IPv6 (`[::1]`) for the whole session while Glances listened on
  IPv4 only, leaving the widget offline after login.

## 1.1.0

- Works with Glances 5 as well as Glances 4. The widget detects which REST API
  version (v4 or v5) the server speaks, and detects again if the server is
  upgraded or downgraded while the widget is running.
- The API URL no longer needs a version: `http://host:61208` is enough. URLs
  that end in `/api/4` (the old default) keep working, also after the server
  moved to Glances 5, which no longer serves `/api/4`.
- The General page shows which API version the server answered with.
- Tests for the version differences (`node --test tests/`).

## 1.0.1

- Long AMP results wrap over up to three lines.

## 1.0.0

- First release.
