.PHONY: setup db-up db-down db-logs db-migrate db-seed db-reset \
        api server vanilla wasm auto avalonia-desktop avalonia-browser \
        flutter-run flutter-run-hot flutter-run-chrome flutter-web flutter-apk flutter-check \
        build build-web build-avalonia

setup: db-up db-migrate db-seed

db-up:
	docker compose up -d --wait

db-down:
	docker compose down

db-logs:
	docker compose logs -f mariadb

db-migrate:
	dotnet tool restore
	dotnet ef database update --project Demo.Data

db-seed:
	dotnet run --project Demo.Seeder

db-reset:
	docker compose down -v
	docker compose up -d --wait
	dotnet ef database update --project Demo.Data

# The single API every client talks to.
api:
	dotnet run --project Demo.Api --launch-profile http

# Blazor hosts.
server:
	dotnet run --project BlazorServer --launch-profile http

vanilla:
	dotnet run --project blazor-server-vanilla/BlazorServerVanilla.csproj --launch-profile http

wasm:
	dotnet run --project BlazorWasmPWA --launch-profile http

auto:
	dotnet run --project BlazorAuto/BlazorAuto --launch-profile http

# Avalonia hosts.
avalonia-desktop:
	dotnet run --project Avalonia/Avalonia.Desktop

avalonia-browser:
	dotnet run --project Avalonia/Avalonia.Browser --launch-profile Avalonia.Browser

# Quick headless preview. Release mode has no debug-service wait and no Chrome.
flutter-run:
	cd flutter && flutter run -d web-server --release --web-hostname 0.0.0.0 --web-port 8080 --dart-define=API_BASE_URL=http://localhost:5231/

# Hot-reload debug server. This waits for the Dart debug service, so be patient
# for the "is being served at" line before opening the URL.
flutter-run-hot:
	cd flutter && flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 --dart-define=API_BASE_URL=http://localhost:5231/

# Use this only on a machine with a graphical Chrome.
flutter-run-chrome:
	cd flutter && flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=http://localhost:5231/

flutter-web:
	cd flutter && flutter build web --release --base-href /flutter/ --dart-define=API_BASE_URL=https://mobile-eval.suryapamenang.com/api/

flutter-apk:
	cd flutter && flutter build apk --release --dart-define=API_BASE_URL=https://mobile-eval.suryapamenang.com/api/

flutter-check:
	cd flutter && flutter analyze && flutter test

build:
	dotnet build Demo.slnx

build-web: build

build-avalonia:
	dotnet build Avalonia/Avalonia.Desktop/Avalonia.Desktop.csproj
	dotnet build Avalonia/Avalonia.Browser/Avalonia.Browser.csproj
