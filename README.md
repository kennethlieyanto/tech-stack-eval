# FoodHub — one API, four mobile clients

A super-app-style restaurant demo built on a single ASP.NET Core API. The home
screen looks like Gojek/Grab (service grid, promo, nearby restaurants), but only
the **Food** service is wired up. Every other service is a dummy tile that shows
“coming soon” and never changes route.

All clients are **mobile-only**. On a phone they fill the viewport; on desktop
they render as a centered 430 px phone frame. No desktop responsive layout.

## Clients

| Client | Project | URL | Hosting model |
| --- | --- | --- | --- |
| Blazor Server | `BlazorServer` | http://localhost:5191 | Interactive Server |
| Blazor WASM PWA | `BlazorWasmPWA` | http://localhost:5138 | WebAssembly + manifest/service worker |
| Blazor Auto | `BlazorAuto/BlazorAuto` | http://localhost:5147 | Server prerender → WASM |
| Avalonia Desktop | `Avalonia/Avalonia.Desktop` | native window | Desktop |
| Avalonia Browser | `Avalonia/Avalonia.Browser` | http://localhost:5235 | WebAssembly |
| API | `Demo.Api` | http://localhost:5231 | ASP.NET Core minimal API |

The three Blazor hosts share one Razor UI library, so the same screens run on
three different hosting models. Avalonia has a native XAML twin of the same app.

## Run it

```bash
# 1. Database + migrations + seed
make setup

# 2. API (leave this running)
make api

# 3. Pick a client in another terminal
make server
make wasm
make auto
make avalonia-desktop
make avalonia-browser
```

If you already have MariaDB running and migrated, `make api` is enough.

The API base URL is `http://localhost:5231` and can be overridden with
`ApiBaseUrl` in the host `appsettings.json` (or in
`BlazorWasmPWA/wwwroot/appsettings.json` for the standalone WASM app).
Avalonia reads `FOODHUB_API_URL` and falls back to the same localhost URL.

## What is implemented

- **Home** — FoodHub coral gradient hero, location, search,
  8-service grid, promo banner, popular carousel and nearby restaurant list.
- **Food** — search + open-now/top-rated filters over `GET /api/restaurants`.
- **Restaurant** — hero image, rating, open/closed state, category chips,
  menu, add-to-cart, per-restaurant cart guard.
- **Cart** — quantities, line totals, empty state.
- **Checkout** — customer name, table number, notes → `POST /api/orders`.
- **Orders** — active/past filters over `GET /api/orders`.
- **Order detail** — status timeline, items, totals, notes.
- **Profile** — dummy account, live order count, and inert account/support
  rows that show a toast.

Dummy services (Ride, Car, Send, Groceries, Pharmacy, Spa, Bills) have no
routes/pages: selecting one shows a snackbar or Avalonia toast only.

## Structure

```text
Demo.Api / Demo.Data / Demo.Seeder   single restaurant + order API
Shared/Demo.ApiClient                DTOs and typed HttpClient used by all four clients
Shared/Demo.App.Shared               shared MudBlazor mobile UI for the Blazor hosts
BlazorServer                         Blazor Server host
BlazorWasmPWA                        Blazor WASM host with PWA manifest/service worker
BlazorAuto                           Blazor Auto host (server + client projects)
Avalonia/Avalonia                    native Avalonia UI, view models and API client
```

`Demo.Api` already exposes everything the UI needs; no API changes were required.
CORS is open for the demo clients.
