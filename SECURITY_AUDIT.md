# Security & Privacy Audit — Phase 6

> 2026-11-27. Policies are in `SECURITY_GUIDELINES.md`; this file records what was checked and the result.

| Check | Method | Result |
|---|---|---|
| Credentials in source | `grep` for key/secret/password/service_role, plus an automated test (`quality_test.dart`: no `service_role`, `sb_secret_`, private keys or Google API keys in `lib/`) | ✅ None. No API key of any kind is needed or present |
| Credentials in builds | The only build-time value is `CONTENT_BASE_URL` (a public URL), and it is empty by default | ✅ |
| Signing secrets in git | `.gitignore` covers `/android/key.properties`, `*.jks`, `*.keystore`; `git status` shows none | ✅ |
| Admin access | No backend deployed. The design restricts writes to the publisher role via RLS, and a database constraint blocks publishing without approval (`backend/supabase/schema.sql`) | ✅ Design; ⚠️ not deployed or tested |
| Public permissions | Design: public bucket allows read-only access, and tables expose only `published` rows | ✅ Design |
| HTTPS | The sync service refuses non-https base URLs and absolute or `..` URL paths (tested) | ✅ |
| Downloaded content validation | SHA-256, size, schema, app version, validator, approval gate, illustration presence, path-traversal guards (27 sync tests) | ✅ |
| Unauthorized content modification | Every launch re-verifies the hashes of the active pack, rolls back if it is damaged, and staging never touches the active pack | ✅ |
| Android permissions | Release manifest: `INTERNET` only (optional updates). Debug and profile manifests have `INTERNET` from the Flutter template | ✅ Minimal |
| iOS permissions | No `NS…UsageDescription` keys; no tracking | ✅ |
| Dependencies | `flutter pub outdated`: all **direct** dependencies up to date. 8 transitive packages have minor or patch updates; pub reported no security advisories | ✅ Recommend `flutter pub upgrade` before release |
| Personal data | None collected. Preferences stay on the device. No analytics, ads or crash reporting | ✅ |
| Authentication / ads / analytics | Not present | ✅ |
| Privacy policy | `PRIVACY_POLICY.md` plus in-app text (3 languages), matching the actual behaviour | ✅ (hosting URL and contact still to be filled in) |

## Open items
1. **Manifest signing (Ed25519):** recommended before enabling online updates, to defend against a compromised publisher account.
2. **Hosting logs:** confirm whether the chosen host keeps IP logs, and update the privacy policy and data-safety answers accordingly.
3. **Release keystore:** must be created and stored securely by the owner (not done; requires approval).
