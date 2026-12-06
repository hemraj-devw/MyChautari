# iOS → TestFlight from GitHub Actions

`.github/workflows/ios-testflight.yml` runs on a macOS runner. It builds the
app, signs it with Xcode automatic signing (team `DJJ9N7HXYG`), and uploads it
to TestFlight with the App Store Connect CLI (`asc publish testflight
--upload-only`). It never submits for App Review.

This folder (`App/`) must be the root of the GitHub repository.

## One-time setup

1. **The app record.** Open App Store Connect, then Apps. Create the app with bundle ID
   `net.mychautari.app` if it isn't there yet. Copy its numeric **Apple ID**
   from App Information. That number is `ASC_APP_ID`.
2. **The API key.** Open App Store Connect, then Users and Access, then Integrations, then
   App Store Connect API, then Team Keys, then **+**. Give the key the **Admin** role, which Xcode
   cloud signing needs to create the distribution certificate. Note the
   **Key ID** and the **Issuer ID**, and download `AuthKey_XXXX.p8`. You can download it only once.
3. **Base64-encode the key** (PowerShell):
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\AuthKey_XXXX.p8")) | Set-Clipboard
   ```
4. **Add the repository secrets** under GitHub repo, then Settings, then Secrets and variables, then Actions:

   | Secret | Value |
   |---|---|
   | `ASC_KEY_ID` | Key ID from step 2 |
   | `ASC_ISSUER_ID` | Issuer ID from step 2 |
   | `ASC_PRIVATE_KEY_B64` | Output of step 3 |
   | `ASC_APP_ID` | Numeric Apple ID from step 1 |
   | `API_BASE` | `https://mychautari.net` (must be https) |

   No map key is needed: the app always uses OpenStreetMap (free). The Google
   Maps code is still in the project but is never used, so `GOOGLE_API_KEY` and
   `IOS_MAPS_API_KEY` can be left unset.

## Running it

Go to Actions, then **iOS → TestFlight**, then **Run workflow**, and enter the version (e.g.
`1.0.0`). The build number is the run number, so every run uploads a new build.
After processing, the build appears in TestFlight. Internal testers can install it
once it's added to an internal group, or right away if the group has automatic
distribution turned on.

The IPA, the obfuscation symbols (`build/symbols`, needed to read crash stack
traces) and the upload result are kept as a run artifact for 30 days.

## Before submitting for App Review (later)

Finish the "todo" items in `.app-review-readiness.json` and fill in
`REVIEW-NOTES.md` first. Then submit with the asc-release-flow skill. Always run
a dry run before the `--confirm` run:
```
asc validate --app "$ASC_APP_ID" --version "1.0.0" --platform IOS --output table
asc review submit --app "$ASC_APP_ID" --version "1.0.0" --build-id "<BUILD_ID>" --dry-run --output table
```
