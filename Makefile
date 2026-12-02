.PHONY: setup db-up db-down db-logs db-migrate db-seed db-reset \
        api server vanilla wasm auto avalonia-desktop avalonia-browser \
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

build:
	dotnet build Demo.slnx

build-web: build

build-avalonia:
	dotnet build Avalonia/Avalonia.Desktop/Avalonia.Desktop.csproj
	dotnet build Avalonia/Avalonia.Browser/Avalonia.Browser.csproj
