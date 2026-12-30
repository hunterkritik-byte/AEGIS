# Contributing to AEGIS

Thanks for helping improve AEGIS. The project is early-stage, so small, focused changes are easiest to review.

## Before making a change

1. Read the [README](README.md), [roadmap](ROADMAP.md), and [security policy](SECURITY.md).
2. Check existing issues and discussions to avoid duplicate work.
3. For significant changes, open an issue first to agree on scope and expected behavior.

## Development

- Use Node.js 20 or newer for the web project.
- Install dependencies with `npm install`.
- Run `npx tsc --noEmit` before submitting.
- Run `npm run build` and resolve any build failures.
- Keep changes focused and include tests when adding logic.

## Security and privacy

- Never commit credentials, tokens, private keys, personal data, or production exports.
- Do not add hidden collection, stealth behavior, or permission bypasses.
- Treat connected devices and files as untrusted input.
- Keep inspection scoped to assets the operator owns or is authorized to inspect.
- Explain permissions, data access, and remediation effects to users.

## Pull requests

Describe the problem, the change, how it was tested, and any limitations. Include screenshots for visible UI changes where useful. Avoid claiming a feature is supported until it has been implemented and verified.
