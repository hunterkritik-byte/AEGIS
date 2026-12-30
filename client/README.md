# AEGIS client preview

The Flutter client is a shared UI for Android, Windows, macOS and Linux.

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
- Honest status display for features not connected yet.

The client does not inspect devices, detect malware, or remediate files. The Android workflow currently creates a debug APK for preview testing; desktop outputs are unsigned preview bundles. They are not production-signed installers.
