# AEGIS

**See the signal. Stay in control.**

AEGIS is an early-stage security toolkit focused on careful device inspection, evidence-led threat analysis, and safer response workflows.

> **Development status:** AEGIS is not a production security product yet. Public release installers are not available. Platform labels and roadmap items describe planned work, not verified capabilities.

## Project principles

- **Permission-aware inspection:** inspect only data exposed through an explicitly selected, authorized connection method.
- **Evidence-led findings:** show hashes, rule identifiers, and supporting context rather than unexplained alerts.
- **Review-first response:** no silent destructive cleanup; remediation should be explicit, reversible where possible, and auditable.
- **Honest limitations:** USB connection alone does not unlock protected phone data, and no tool can guarantee removal of every threat.

## Current web platform

- Next.js App Router website.
- Supabase project provisioned for release metadata, scan reports, and checkout records. Core public tables have row-level security enabled.
- Stripe Checkout route is test-only and is not a live payment service.
- Vercel production deployment: https://aegis-solo-612d.vercel.app/

## Development status

| Area | Status |
|---|---|
| Website | Published |
| Windows workstation | In development |
| Android USB inspection | Planned |
| Linux and macOS | Roadmap |
| Public installers | Not yet published |
| Live payments | Not enabled |

See [ROADMAP.md](ROADMAP.md) for planned milestones.

## Repository guide

- [Security policy](SECURITY.md) — private vulnerability reporting and safe testing expectations.
- [Contributing](CONTRIBUTING.md) — development and contribution guidelines.
- [Roadmap](ROADMAP.md) — planned work and non-goals.

## Local web development

Requirements: Node.js 20 or newer.

```bash
npm install
cp .env.example .env.local
npm run dev
```

For a production build:

```bash
npx tsc --noEmit
npm run build
```

Set only the environment variables required by the feature being developed. Never commit `.env.local`, service-role credentials, Stripe secrets, webhook secrets, or other private keys. Server-only credentials must never use a `NEXT_PUBLIC_` prefix.

## Security

Only test systems and data you own or are explicitly authorized to inspect. Do not bypass device protections, collect private data without consent, or perform destructive remediation based only on an uncertain detection. Read [SECURITY.md](SECURITY.md) before reporting a vulnerability.

## License

License terms will be published with the first tagged source release.
