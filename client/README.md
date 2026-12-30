# AEGIS client preview

The Flutter client is a shared workspace UI for Android, Windows, macOS and Linux.

## First launch

1. Install the platform build from a GitHub Actions artifact or an official GitHub Release.
2. Enter the AEGIS API URL: `https://aegis-api-6ess.onrender.com`.
3. Enter your Supabase project URL and public anon/publishable key from the Supabase project settings.
4. Create an account or sign in.

Never enter a Supabase service-role key or database password in the client.

## Current functionality

- Supabase email/password sign-in and account creation.
- API connectivity and role display.
- Owner-scoped list of saved inspection requests.
- Windows-only local on-demand scanning screen.
- Honest status display for features not connected yet.

## Windows local scanner

The Windows desktop build exposes a local scanner screen. It lets the user select a file or folder and invokes the locally installed `clamscan` executable directly, without a shell. It uses conservative scan limits and a process timeout, separates malware detections from limit-exceeded warnings, and can save a JSON report.

Requirements:
- ClamAV installed on the Windows PC, with `clamscan.exe` available on PATH.
- ClamAV signatures initialized and kept current.
- The app is run as the signed-in Windows user; it does not request administrator elevation.

The scan runs locally; selected file contents are not uploaded to the AEGIS API. The scanner does not delete, quarantine, repair, or modify files. A clean result is not proof that files are safe, and a limit warning means the scan is incomplete. Keep Windows Security or other endpoint protection enabled.

This UI integration is a preview until the Windows build workflow succeeds and it is tested on a Windows machine with ClamAV installed.

The Android workflow currently creates a debug APK for preview testing; desktop outputs are unsigned preview bundles. They are not production-signed installers.
