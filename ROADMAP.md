# AEGIS Roadmap

AEGIS is under active development. This roadmap describes intended work, not shipped capabilities. Items move to complete only after implementation and verification.

## Foundation

- [x] Publish the project website and repository links.
- [x] Establish a Supabase project with row-level security enabled on core tables.
- [ ] Add automated type-check and production-build CI.
- [ ] Document architecture, threat model, data handling, and release process.
- [ ] Add a maintainer-reviewed security reporting process.

## First usable workstation release

- [ ] Windows device inventory and explicit user-selected file inspection.
- [ ] SHA-256 hashing and transparent scan reports.
- [ ] Local signature/rule scanning with versioned rule metadata.
- [ ] Safe handling of archives and untrusted files.
- [ ] Exportable reports with no secrets or unnecessary personal data.
- [ ] Signed release artifacts and published SHA-256 checksums.

## Android inspection

- [ ] Detect a connected Android device and show its connection state.
- [ ] Inspect only files and metadata exposed through the selected connection method.
- [ ] Explain permission limits and distinguish unavailable data from clean results.
- [ ] Add optional diagnostics only when the device owner explicitly enables the required developer interface.

## Response and reliability

- [ ] Quarantine workflow with explicit confirmation and restore path.
- [ ] Evidence integrity checks and audit events.
- [ ] False-positive review and rule update workflow.
- [ ] Automated tests for parser boundaries, permissions, and failure handling.

## Later exploration

- [ ] Linux and macOS support.
- [ ] Optional endpoint telemetry with clear consent and resource limits.
- [ ] Network and cloud security integrations, scoped to assets the operator is authorized to assess.

## Non-goals

AEGIS will not promise universal malware removal, bypass device protections, silently collect private data, or perform destructive remediation based only on an unverified detection.
