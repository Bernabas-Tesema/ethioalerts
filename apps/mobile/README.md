# EthioAlert Mobile

Flutter client for Ethiopia's national emergency-alert service. It provides alert
updates, a live incident map, nearby help, incident reporting, and an SOS flow.

## Run

```bash
cd apps/mobile
flutter pub get
flutter run
```

If `android/` and `ios/` platform projects are not present, generate them first:

```bash
flutter create . --project-name ethio_alert
```

Then merge the permission entries in this repository's
`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist` into the
generated platform files. Configure Firebase separately before enabling messaging.

Pass the API host at build time:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.et
```

The app remains usable without a network connection by showing cached or mock
alerts. Low data mode favors text-first content and avoids map imagery where possible.
