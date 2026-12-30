# AEGIS Architecture Overview

## Status

This document describes the intended architecture. It is not a claim that all components are implemented.

## Components

### Web control plane

The Next.js application provides project information, release discovery, and (in a later phase) authenticated user-facing views. It must not make privileged device decisions or expose server credentials to the browser.

### Go security core (planned)

The Go service is intended to own policy decisions, authorization checks, job coordination, and audit event creation. Every operation that can inspect or change a device must be scoped to an authorized target and explicit user intent.

### Local inspection agents (planned)

Platform-specific agents will collect only the information available through supported operating-system interfaces. Agents should run with the least privilege needed, expose their permission level, and avoid hidden persistence or stealth behavior.

### Analysis engine (planned)

Offline analysis will process file metadata, cryptographic hashes, signatures, and versioned detection rules. Parsers must treat files as hostile input, enforce resource limits, and isolate risky formats. Findings should include evidence and confidence context.

### Data services

Supabase/Postgres is provisioned for application records such as release metadata and user-owned scan reports. Row-level security must be enabled and tested for every user-scoped table. Service credentials must remain server-side.

## Trust boundaries

1. Browser to web server: validate all input; never trust client-supplied identity or payment state.
2. Web server to database: use least-privilege access and explicit row ownership.
3. Host agent to analysis engine: treat collected metadata and file contents as untrusted.
4. Device boundary: USB connectivity does not imply authorization to access protected data.
5. Remediation boundary: require explicit confirmation, preserve evidence, and provide a recovery path.

## Core invariants

- Authorization is checked before every sensitive operation.
- A scan is read-only by default.
- Detection is not proof; uncertain findings are presented for review.
- Remediation is never silently destructive.
- Audit records do not contain secrets or unnecessary personal information.
- Every released binary is accompanied by version, platform, architecture, and SHA-256 metadata.
