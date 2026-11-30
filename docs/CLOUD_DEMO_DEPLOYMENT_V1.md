# AA ONE HIS cloud demo deployment

## Architecture

- Vercel project: `aa-one-his-demo` for the tablet-friendly prototype.
- Neon: synthetic PostgreSQL database connected to Production and Preview.
- API: container deployment using the repository `Dockerfile`, with `HOST=0.0.0.0` and `PORT=3000`.
- The API must receive `DATABASE_URL`, `SESSION_HOURS`, `ALLOW_DEV_HEADER_AUTH=false`, and a strong `MONITORING_TOKEN` as secrets.

## Deployment gate

Do not publish the public demo until the API container is deployed and the Vercel frontend points to its HTTPS API base URL. A frontend-only deployment would show screens but login and workflows would fail.

## Required provider action

Create a container service on an approved host such as Render, Railway, Fly.io, or Vercel Functions with container-image support. Connect the service to the Neon `STORAGE_DATABASE_URL` value and run the existing migrations plus synthetic scenario seed. Keep real-patient data and government submissions disabled.

## Verification before sharing the tablet URL

1. `GET /api/v1/health/live` returns `{"status":"ok"}`.
2. Login succeeds with the synthetic demo account.
3. Registration, OPD, ER, inpatient, diagnostics, billing, reports and administration load successfully.
4. HTTPS is enforced and the API rejects unauthenticated requests.
5. No production or real-patient data is present.
