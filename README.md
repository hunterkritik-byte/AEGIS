# AEGIS

**See the signal. Stay in control.**

AEGIS is a review-first security toolkit with an early on-demand local malware scan prototype. It is not a complete antivirus suite and does not provide real-time protection.

## Local malware scanning preview

The repository includes a local scanner wrapper around the established ClamAV engine:

- Scans only a file or folder explicitly selected by the operator.
- Uses the installed ClamAV engine and its locally maintained signatures.
- Produces a JSON report with detected signatures and scan metadata.
- Does not delete, quarantine, repair, or upload files.
- Requires ClamAV and current signatures to be installed separately.

See [analysis/SCANNER.md](analysis/SCANNER.md) for installation requirements and usage. A clean result is not proof that a file is safe. Keep your existing endpoint protection enabled.

## What else exists

- Next.js website and Go API control-plane source.
- Supabase schema for roles, inspection requests, findings, and audit events.
- Supabase Auth verification and role lookup in the Go API source.
- Python evidence normalizer for SHA-256 and byte length.
- Flutter workspace preview and documented device-agent contract.

## What is not ready

- No real-time or always-on protection.
- No automatic quarantine, cleanup, or file repair.
- No native scanner integration inside the Flutter client.
- No paired device-agent dispatch or Android protected-data inspection.
- No signed production installers or independently validated antivirus release.

## Downloads

Verified releases, when available, will be attached to [GitHub Releases](https://github.com/hunterkritik-byte/AEGIS/releases). Do not download unofficial files from issue comments or third-party mirrors.

## API configuration

The Go API requires these Render environment variables (set them in the Render Dashboard; never commit their values):

- DATABASE_URL: Supabase Postgres connection string, preferably using the pooler and a dedicated least-privilege database role.
- SUPABASE_URL: project URL.
- SUPABASE_ANON_KEY: public anon/publishable key used to verify bearer sessions through Supabase Auth.

The API uses Supabase Auth and the aegis.memberships table for viewer, analyst, operator, and admin roles. New users default to viewer.

## Platform principles

- Inspect only user-selected data through documented OS permissions.
- Require explicit authorization and scope confirmation.
- Preserve evidence and explain what was actually checked.
- Keep remediation disabled until reversible, auditable workflows exist.
- Never bypass device protections, collect credentials, or run stealth agents.

## Development

Web app: Node.js 20+.

    npm install
    cp .env.example .env.local
    npm run dev

API: Go 1.23+ in api/.

Local scanner: Python 3.10+ and ClamAV with updated signatures. See analysis/SCANNER.md.

Tests:

    python -m unittest discover -s analysis -p "test_*.py" -v

See [agent contract](docs/agents/README.md), [security policy](SECURITY.md), and [roadmap](ROADMAP.md).
