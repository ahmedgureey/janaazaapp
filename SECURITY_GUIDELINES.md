# Security Guidelines — Hagidda Janaasada

> Phase 5 · 2026-11-27

## 1. Threat model (summary)

| Threat | Mitigation |
|---|---|
| Altered religious content in transit | HTTPS only (non-https base URLs and `url_path`s are refused), plus a SHA-256 and size check for every file |
| Compromised host serving bad content | The in-app validator plus the approval gate (every item `approved` with a scholar reviewer). Malformed packs are rejected. See residual risk below. |
| Partial or corrupted download | Staging folder, verify-then-rename, atomic pointer swap, and re-verification of hashes on every launch |
| Path traversal via manifest | Version strings limited to `[0-9A-Za-z.-]`; asset paths must start with `assets/illustrations/` and must not contain `..` or `\`; `url_path` must not be absolute or contain `..` or `://` |
| Resource exhaustion | Manifest ≤ 256 KB, each file ≤ 5 MB, ≤ 300 assets, 20 s timeout per request, at most one automatic check per 24 h |
| Leaked admin credentials | **No keys of any kind in the app or the repository.** Downloads are anonymous from a public bucket. |
| Unpublished or unverified content exposed | Never uploaded. `build_pack.js` refuses non-approved items, the database constraint blocks publishing without approval, and the app rejects any unapproved item |

## 2. Rules
1. **Never put credentials in the Flutter app**: no Supabase `service_role` key, no anon key (not needed for public files), and no admin passwords. `CONTENT_BASE_URL` is a public URL, not a secret.
2. **Never commit secrets.** `.env` files and service keys stay out of git. `dist/` is ignored.
3. **Admins act only through the dashboard or CLI**, with RLS roles (editor, scholar, publisher). See `backend/supabase/schema.sql`.
4. **Public access is read-only**: a public Storage bucket allows GET only, and writes require the publisher role.
5. **Validate everything remote** before it touches the active content (§1).
6. **No user accounts**: no registration, login, email, phone verification or profiles.
7. **No personal data:** the app sends only plain GET requests for static files. No device IDs, no analytics, no tracking, and no crash reporting without explicit owner approval.
8. **Android `INTERNET` permission** is declared only for optional updates. It is a normal permission, so users see no prompt. Nothing essential needs it.

## 3. Residual risks and recommendations

| Risk | Recommendation |
|---|---|
| Someone with publisher access uploads a pack that *claims* approval | Restrict the publisher role to 1–2 people. Keep `content_versions.approved_by` as an audit trail. **Optional hardening:** sign `manifest.json` with an Ed25519 key held offline and verify the signature in the app (the public key goes in the app). Not implemented yet, to avoid key-management overhead before a backend exists. |
| Hosting account takeover | Enable 2FA on the Supabase or GitHub account; use a separate organization for production. |
| TLS interception on rooted devices | Accepted. The hash check prevents silent corruption but not a deliberate attacker on the user's own device. |
