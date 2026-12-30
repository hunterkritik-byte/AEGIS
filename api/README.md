# AEGIS API

Go HTTP API control plane. It is not yet a scanner or agent-dispatch service.

## Required server environment

Set these values in the Render Dashboard, not in Git:

- `DATABASE_URL` — Supabase Postgres connection string.
- `SUPABASE_URL` — Supabase project URL.
- `SUPABASE_ANON_KEY` — Supabase publishable/anon key.

The server validates bearer tokens through Supabase Auth and loads the caller's role from `aegis.memberships`. Roles are `viewer`, `analyst`, `operator`, and `admin`. New users without a membership row are treated as viewers.

## Routes

| Method | Route | Access |
|---|---|---|
| GET | `/healthz` | Public |
| GET | `/v1/status` | Public |
| GET | `/v1/docs` | Public |
| GET | `/v1/me` | Authenticated |
| POST | `/v1/inspections` | Analyst, operator, admin |
| GET | `/v1/inspections` | Authenticated; owner-scoped |
| GET | `/v1/findings` | Authenticated; owner-scoped |

Pass the Supabase access token as `Authorization: Bearer <access_token>`.

## Important limits

- Inspection requests are stored as queued records. They do not trigger device access.
- No device agent is connected or dispatched yet.
- The Python evidence normalizer is a separate service and is not wired into the API.
- Findings are currently a storage endpoint; no detection engine populates them.
- Remediation is not implemented.

Only inspect devices and data you own or are explicitly authorized to assess. Never send secrets or private device contents in API requests.
