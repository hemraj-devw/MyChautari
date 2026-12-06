# Building MyChautari

Configuration is passed at build time with `--dart-define`. Nothing is read
from `.env` any more, and `.env` is no longer bundled into the app.

| Name | Required | Notes |
|---|---|---|
| `API_BASE` | release: yes | Must start with `https://` in release builds (the app refuses to start otherwise). Debug default: `http://10.0.2.2:8081`. |
| `GOOGLE_API_KEY` | yes | Used by the place picker and Geocoding. Restrict it (see below). |
| `LEAFLET_MAP_SEARCH` | no | Default `https://nominatim.openstreetmap.org/search` |
| `LEAFLET_ADDRESS_SEARCH` | no | Default `https://nominatim.openstreetmap.org/reverse` |
| `GEOCODING_ADDR_SEARCH` | no | Default `https://maps.googleapis.com/maps/api/geocode/json` |
| `PAYMENTS_ENABLED` | no | Default `false`: the app is free (no pricing, packages or payments; "Post an ad" uses `GET /api/post-ad`). `true` restores the old package/payment screens. |

## Debug (emulator, local API)

```
flutter run --dart-define=GOOGLE_API_KEY=<your-key>
```

Debug builds may use `http://` to `10.0.2.2` / `localhost` only
(`android/app/src/debug/res/xml/network_security_config.xml`).

## Release

```
flutter build appbundle --release \
  --dart-define=API_BASE=https://<your-domain> \
  --dart-define=GOOGLE_API_KEY=<places-geocoding-key> \
  --obfuscate --split-debug-info=build/symbols

flutter build ipa --release \
  --dart-define=API_BASE=https://<your-domain> \
  --dart-define=GOOGLE_API_KEY=<places-geocoding-key> \
  --obfuscate --split-debug-info=build/symbols
```

Tip: put the values in a JSON file that is not committed and use
`--dart-define-from-file=config/release.json`.

## Google Maps SDK keys (native)

- Android: `MAPS_API_KEY=<android-maps-key>` in `android/local.properties`
  (gitignored), or `-PMAPS_API_KEY=...`. It is injected into the manifest.
- iOS: `MAPS_API_KEY=<ios-maps-key>` in `ios/Flutter/Secrets.xcconfig`
  (gitignored; included from Debug/Release.xcconfig) and read through the
  `GMSApiKey` entry in `Info.plist`.

Use separate keys: Android key restricted to the app's package name + SHA-1,
iOS key restricted to the bundle ID, and the Places/Geocoding key restricted by
API.

## Android release signing

1. `keytool -genkey -v -keystore ~/mychautari-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` (gitignored):
   ```
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=<absolute path to mychautari-upload.jks>
   ```
3. Without this file the release build falls back to the debug key and Gradle
   prints a warning; such a build can't be uploaded to Google Play.

Release builds are minified with R8 (`android/app/proguard-rules.pro`).
