# FoodHub — one API, six clients

A super-app-style restaurant demo built on a single ASP.NET Core API. The home
screen looks like Gojek/Grab (service grid, promo, nearby restaurants), but only
the **Food** service is wired up. Every other service is a dummy tile that shows
“coming soon” and never changes route.

The three **Blazor clients are mobile-only**. On a phone they fill the viewport;
on desktop they render as a centered 430 px phone frame. **Flutter is also
mobile-only**. The **Avalonia app is desktop-first** — resizable window, sidebar
navigation and responsive content grids, following normal Avalonia desktop
patterns.

## Clients

| Client | Project | URL | Hosting model |
| --- | --- | --- | --- |
| Blazor Server | `BlazorServer` | http://localhost:5191 | Interactive Server |
| Blazor Server (Vanilla) | `blazor-server-vanilla` | http://localhost:5291 | Interactive Server, default MudBlazor |
| Blazor WASM PWA | `BlazorWasmPWA` | http://localhost:5138 | WebAssembly + manifest/service worker |
| Blazor Auto | `BlazorAuto/BlazorAuto` | http://localhost:5147 | Server prerender → WASM |
| Avalonia Desktop | `Avalonia/Avalonia.Desktop` | native window | Desktop-first, resizable |
| Avalonia Browser | `Avalonia/Avalonia.Browser` | http://localhost:5235 | WebAssembly, desktop layout |
| Flutter | `flutter/` | http://localhost:8080 | Flutter Web + Android APK |
| API | `Demo.Api` | http://localhost:5231 | ASP.NET Core minimal API |

The three custom-styled Blazor hosts share one Razor UI library, so the same
screens run on three different hosting models. `blazor-server-vanilla` mirrors
the same FoodHub flows with stock MudBlazor components, a mobile-only shell,
and layout-only CSS. Avalonia has a native XAML twin with its own desktop shell,
and `flutter/` is a Flutter Web/Android port with the same mobile-only shell.

## Run it

```bash
# 1. Database + migrations + seed
make setup

# 2. API (leave this running)
make api

# 3. Pick a client in another terminal
make server
make vanilla
make wasm
make auto
make avalonia-desktop
make avalonia-browser

# Flutter web preview, headless mode, no Chrome required (http://localhost:8080)
make flutter-run

# Flutter web with hot reload, headless mode (waits for debug service)
make flutter-run-hot

# Flutter web with graphical Chrome, only on a desktop machine
make flutter-run-chrome

# Flutter release builds
make flutter-check
make flutter-web
make flutter-apk
```

If you already have MariaDB running and migrated, `make api` is enough.

The API base URL is `http://localhost:5231` and can be overridden with
`ApiBaseUrl` in the host `appsettings.json` (or in
`BlazorWasmPWA/wwwroot/appsettings.json` for the standalone WASM app).
Avalonia reads `FOODHUB_API_URL` and falls back to the same localhost URL.

## What is implemented

- **Home** — FoodHub coral gradient hero, location, search,
  8-service grid, promo banner, popular carousel and nearby restaurant list.
- **Food** — search + open-now/top-rated filters over `GET /restaurants`.
- **Restaurant** — hero image, rating, open/closed state, category chips,
  menu, add-to-cart, per-restaurant cart guard.
- **Cart** — quantities, line totals, empty state.
- **Checkout** — customer name, table number, notes → `POST /orders`.
- **Orders** — active/past filters over `GET /orders`.
- **Order detail** — status timeline, items, totals, notes.
- **Profile** — dummy account, live order count, and inert account/support
  rows that show a toast.

Dummy services (Ride, Car, Send, Groceries, Pharmacy, Spa, Bills) have no
routes/pages: selecting one shows a snackbar or Avalonia toast only.

## Structure

```text
Demo.Api / Demo.Data / Demo.Seeder   single restaurant + order API
Shared/Demo.ApiClient                DTOs and typed HttpClient used by all clients
Shared/Demo.App.Shared               shared MudBlazor mobile UI for the Blazor hosts
BlazorServer                         Blazor Server host
blazor-server-vanilla                Mobile-only Blazor Server host with vanilla MudBlazor and layout-only CSS
BlazorWasmPWA                        Blazor WASM host with PWA manifest/service worker
BlazorAuto                           Blazor Auto host (server + client projects)
Avalonia/Avalonia                    native Avalonia UI, view models and API client
flutter                              Flutter web + Android client
```

`Demo.Api` already exposes everything the UI needs; no API changes were required.
CORS is open for the demo clients.

## Preview deployment

The demo is deployed on the internal Kubernetes cluster at
<https://mobile-eval.suryapamenang.com>:

| Path | Client |
| --- | --- |
| `/blazor-server/` | Blazor Server |
| `/blazor-server-vanilla/` | Blazor Server (Vanilla MudBlazor) |
| `/blazor-wasm/` | Blazor WASM PWA |
| `/blazor-auto/` | Blazor Auto |
| `/avalonia/` | Avalonia Browser |
| `/flutter/` | Flutter Web |
| `/api/` | `Demo.Api` |
| `/docs/` | Scalar API reference |
| `/docs/openapi/v1.json` | OpenAPI document |

The API serves root paths (`/restaurants`, `/orders`); the gateway exposes them
under `/api` and strips the prefix. Browser clients use
`ApiBaseUrl=https://mobile-eval.suryapamenang.com/api/`, while the server-side
Blazor hosts call the cluster-local `http://demo-api` directly. Local
development still uses `http://localhost:5231`.

Pushing to `main` runs CI and publishes `sha-<short>` images to GHCR but does not
deploy. Run the `Deploy mobile-eval` workflow to promote the latest successful
`main` build into `kennethl-sp/kubernetes-gitops`; ArgoCD then syncs the preview
environment. The workflow always targets `main`, regardless of the branch
selected in the Actions UI.

The Flutter APK is built on every CI run and uploaded as a workflow artifact.
On `main`, CI also updates the rolling `flutter-latest` GitHub Release with a
debug-signed `foodhub-flutter.apk`:

<https://github.com/kennethlieyanto/tech-stack-eval/releases/download/flutter-latest/foodhub-flutter.apk>

The preview landing page links to both `/flutter/` and that APK.

The first Flutter image creates a new GHCR package. GHCR makes new packages
private even in a public repo, so set
`ghcr.io/kennethlieyanto/tech-stack-eval/flutter` to **Public** once in its
package settings before running the `Deploy mobile-eval` workflow. Later
versions inherit that visibility.
