# FoodHub Flutter client

Flutter Web and Android port of the FoodHub mobile client. It talks to the same
`Demo.Api` as the Blazor and Avalonia clients.

## Run

```bash
# Headless preview, no Chrome and no debug-service wait (http://localhost:8080)
flutter run -d web-server --release --web-hostname 0.0.0.0 --web-port 8080 \
  --dart-define=API_BASE_URL=http://localhost:5231/

# Hot-reload debug mode. Wait for "is being served at" before opening the URL.
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 \
  --dart-define=API_BASE_URL=http://localhost:5231/

# Only on a machine with graphical Chrome
flutter run -d chrome --web-port 8080 \
  --dart-define=API_BASE_URL=http://localhost:5231/

# Release web build for the /flutter/ preview path
flutter build web --release --base-href /flutter/ \
  --dart-define=API_BASE_URL=https://mobile-eval.suryapamenang.com/api/

# Debug-signed Android APK
flutter build apk --release \
  --dart-define=API_BASE_URL=https://mobile-eval.suryapamenang.com/api/
```

The APK is built by `.github/workflows/ci.yaml` and published to the rolling
`flutter-latest` GitHub Release as `foodhub-flutter.apk`.

Web routing uses the hash strategy, so deep links look like
`/flutter/#/restaurant/1`; no extra gateway rewrite is needed beyond the
`/flutter` prefix strip.
