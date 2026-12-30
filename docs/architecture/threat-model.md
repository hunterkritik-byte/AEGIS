# AEGIS Threat Model (Initial)

## Assets

- User files and device metadata inspected by AEGIS.
- Scan results, evidence, and audit events.
- Release artifacts and detection-rule updates.
- Authentication material and server-side credentials.
- Integrity and availability of the AEGIS control plane.

## Threat actors and failure modes

- Malicious files crafted to exploit parsers.
- Untrusted USB devices or misleading device metadata.
- Unauthorized users attempting to access another user's reports.
- Compromised dependencies or tampered release artifacts.
- False positives that could cause data loss.
- Accidental disclosure of credentials in logs, builds, or repository history.

## Security controls

- Treat all external input, files, archives, and device metadata as untrusted.
- Enforce file-size, recursion, time, and memory limits during analysis.
- Use least privilege and explicit authorization for device operations.
- Keep scans read-only by default; make quarantine/recovery a separate reviewed workflow.
- Apply row-level security and test cross-user access denial.
- Keep service-role, signing, Stripe, and webhook secrets out of client code and source control.
- Pin and review dependency updates; run automated type-check and build workflows.
- Publish checksums and, when release signing is implemented, verify signatures before installation.

## Out of scope

The initial product does not claim to bypass OS security boundaries, inspect inaccessible protected storage, guarantee malware removal, or replace a managed endpoint security platform.

## Open questions

- Define the exact agent privilege model for each supported operating system.
- Select the isolation boundary for archive and document parsers.
- Define retention periods and user deletion behavior for reports and evidence.
- Establish release signing and key-rotation procedures.
- Add automated RLS tests and parser fuzzing before a public security release.

This is a living document and must be updated as implementation details change.
