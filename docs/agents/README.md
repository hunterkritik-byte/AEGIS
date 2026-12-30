# Authorized inspection agent contract

Agents must be explicitly installed and paired by a device owner. An agent may inspect only a user-selected local directory or OS-provided metadata after showing the requested scope and receiving confirmation. No privilege escalation, lock-screen bypass, stealth persistence, remote shell, credential collection, or silent file changes.

## Lifecycle
1. User installs the signed platform package.
2. Agent displays its identity and requested read-only scope.
3. User confirms the exact scope locally.
4. Agent sends a short-lived authenticated job request to the AEGIS API.
5. Agent returns only approved metadata and evidence hashes.
6. User reviews findings; remediation remains disabled unless separately implemented and explicitly confirmed.

## Current status
This is a protocol boundary, not a working device agent. The API records authorized inspection requests but does not dispatch jobs or access devices yet. Android must use documented permission and Storage Access Framework APIs; desktop agents must use OS-native file permissions.
