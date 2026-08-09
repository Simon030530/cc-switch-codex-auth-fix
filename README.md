# CC Switch Codex OAuth overwrite workaround

This repository documents a Windows-specific failure mode observed with CC Switch 3.19.2 and Codex authentication.

## Symptom

After Windows shutdown/startup, Codex is logged out or `~/.codex/auth.json` changes from ChatGPT OAuth credentials to an API-key-shaped credential. Closing CC Switch can also interrupt an active Codex session because the current proxy owns the request path.

## Observed cause

On startup after an abnormal or unobserved exit, CC Switch restores the Codex `Live` configuration from its SQLite backup and may immediately re-take over Codex through its local proxy. The restored configuration can replace the current OAuth-backed `auth.json` state. This is an observed behavior of CC Switch 3.19.2, not an official CC Switch guarantee for every installation.

## Non-destructive workaround

1. Keep CC Switch running while diagnosing an active Codex session.
2. Disable Codex Live takeover in CC Switch settings/database using the supported UI or a reviewed local backup procedure.
3. Keep alternative-provider credentials in `config.toml` under the provider configuration instead of in `auth.json`.
4. Remove stale Codex Live backups only after creating a recoverable backup.
5. Re-authenticate Codex with **Sign in with ChatGPT**.
6. Verify after a normal reboot that OAuth remains selected and Codex Live takeover remains disabled.

The exact database schema and settings names can vary by CC Switch release. Do not run a migration script without first inspecting the local schema and making a backup.

## What this repository does not contain

- `auth.json`, SQLite databases, backups, access tokens, API keys, refresh tokens, or account identifiers.
- A universal one-click migration script. A script that writes credentials or changes proxy ownership without validating the local release is unsafe to publish as a generic fix.

## Diagnosis

Use the read-only script in `scripts/diagnose.ps1` to report credential shape, local-proxy references, and CC Switch process state. It intentionally redacts values and does not modify files.

## Evidence classification

- Confirmed in one Windows installation: CC Switch 3.19.2 startup restored a Codex Live backup and re-took over Codex.
- Confirmed after workaround: OAuth stayed selected across reboot while Codex Live backup count remained zero.
- Not claimed: that every CC Switch installation or future release has the same behavior.

## License

MIT
