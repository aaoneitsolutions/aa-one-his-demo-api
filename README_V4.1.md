# AA ONE HIS v4.1 — Integrated Synthetic Login

Validated locally with synthetic data:

- UI and API served from the same LAN application origin.
- PostgreSQL-backed `DEMO-QZ` facility login.
- Bearer session stored only in browser session storage.
- Protected session identity and facility display.
- Database readiness state shown on login and dashboard.
- Logout revokes the server session and clears the browser session.
- Production-blocked synthetic demo-account bootstrap.

Demo access for this local development instance:

- URL: `http://127.0.0.1:3100/` when started with port 3100.
- Facility: `AA ONE Synthetic General Hospital — Demo` (`DEMO-QZ`).
- Username: `demo.admin`.
- Password: `AAOne-Demo-2026!` for the current synthetic development database only.

This is not clinical-use or production authorization. Replace all development credentials and complete deployment qualification before any controlled pilot.
