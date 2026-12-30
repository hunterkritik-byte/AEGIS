# AEGIS Platform

AEGIS is a cybersecurity toolkit focused on careful device inspection, threat analysis, and safer response workflows.

## Web platform
- Next.js App Router website
- Supabase project for release metadata, scan reports, and order records
- Stripe Checkout pay-what-you-want contribution flow (test mode only)
- Vercel deployment target

## Environment
Copy `.env.example` to `.env.local`. Configure Supabase public URL/key and Stripe test secret on the server. Never put service-role or Stripe secret keys in browser variables.

## Development
```bash
npm install
npm run dev
```

## Current limitations
Release binaries are not yet published. The download area will remain unavailable until maintainers upload verified packages and publish release metadata. Stripe checkout is intentionally test-mode only in this initial setup.
