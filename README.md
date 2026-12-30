# AEGIS

**See the signal. Stay in control.**

AEGIS is an early-stage, review-first security toolkit. The current release is a development preview, not a complete malware scanner or remediation product.

## What exists today

- Next.js website and Go API control-plane source.
- Supabase schema for user roles, inspection requests, findings, and audit events, with row-level security enabled.
- Supabase Auth verification and role lookup in the Go API source.
- A small Python evidence normalizer that computes SHA-256 and byte length only. It does **not** detect malware.
- A documented contract for future user-authorized device agents.

## What is not ready

- No public Windows, macOS, Linux, or Android installer has been released.
- No native desktop or Android client is implemented yet.
- Device-agent pairing and dispatch are not implemented.
- The Python normalizer is not wired into the Go API job flow.
- No malware-detection ruleset or remediation engine is shipped.

## Downloads

When verified builds are published, they will be attached to [GitHub Releases](https://github.com/hunterkritik-byte/AEGIS/releases). The website's Downloads section points to the same release page. Do not download unofficial files from issue comments or third-party mirrors.

## API configuration

The Go API requires these Render environment variables (set them in the Render Dashboard; never commit their values):

- `DATABASE_URL`: Supabase Postgres connection string, preferably using the pooler and a dedicated least-privilege database role.
- `SUPABASE_URL`: project URL.
- `SUPABASE_ANON_KEY`: publishable/anon key used only to verify bearer sessions through Supabase Auth.

The API uses Supabase Auth to validate access tokens and the `aegis.memberships` table for roles: `viewer`, `analyst`, `operator`, and `admin`. New users default to `viewer`; an authorized project administrator must grant elevated roles. The API build currently needs its Go module checksums generated with `go mod tidy` (or a Render build command of `go mod tidy && go build -o aegis-api .`).

## Platform principles

- Inspect only user-selected data through documented OS permissions.
- Require explicit authorization and scope confirmation.
- Preserve evidence and explain what was actually checked.
- Keep remediation disabled until reversible, auditable workflows exist.
- Never bypass device protections, collect credentials, or run stealth agents.

## Development

Web app: Node.js 20+.

```sh
npm install
cp .env.example .env.local
npm run dev
```

API: Go 1.23+ in `api/`.

Python evidence normalizer: Python 3.10+ in `analysis/`; it requires `AEGIS_ENGINE_TOKEN` and should remain on a private network.

See [agent contract](docs/agents/README.md), [security policy](SECURITY.md), and [roadmap](ROADMAP.md).
