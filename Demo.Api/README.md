# Demo.Api

Minimal restaurant / menu ordering API for UI demos. It uses MariaDB in Docker,
EF Core code-first migrations in a separate `Demo.Data` project, and Scalar for a
browsable API UI. There is no real ordering logic (no payments, inventory, or auth).

## Run it

Prerequisites: .NET 10 SDK and Docker.

```bash
# from the repository root
docker compose up -d

dotnet tool restore

# apply the schema explicitly
dotnet ef database update --project Demo.Data

# optional: insert the demo restaurants, menu items, and orders
dotnet run --project Demo.Api -- --seed

# start the API
dotnet run --project Demo.Api --launch-profile http
```

Open <http://localhost:5231/scalar/v1> for the API UI, or
<http://localhost:5231/openapi/v1.json> for the raw OpenAPI document.

The API never migrates or seeds on startup. Both steps are explicit commands.

## Layout

| Path | Purpose |
| --- | --- |
| `docker-compose.yml` | MariaDB 11.4 container, healthcheck, and persistent volume |
| `Demo.Data/` | EF Core entities, `DemoDbContext`, seed data, and migrations |
| `Demo.Api/Endpoints/` | Minimal API CRUD endpoint groups |
| `Demo.Api/Contracts/` | Request/response DTOs and mappings |

The EF Core provider is Pomelo 9, which is built for EF Core 9. The projects target
`net10.0` and use EF Core 9 packages because Pomelo has no EF Core 10 release yet.

## Endpoints

### Restaurants

- `GET /api/restaurants`
- `GET /api/restaurants/{id}`
- `POST /api/restaurants`
- `PUT /api/restaurants/{id}`
- `DELETE /api/restaurants/{id}`

### Menu

- `GET /api/restaurants/{restaurantId}/menu`
- `POST /api/restaurants/{restaurantId}/menu`
- `PUT /api/menu-items/{id}`
- `DELETE /api/menu-items/{id}`

### Orders

- `GET /api/orders?restaurantId=1&status=Preparing`
- `GET /api/orders/{id}`
- `POST /api/orders`
- `PATCH /api/orders/{id}/status`
- `DELETE /api/orders/{id}`

Valid order statuses: `Pending`, `Preparing`, `Ready`, `Completed`, `Cancelled`.

Sample requests live in `Demo.Api.http`.

## EF Core workflow

The local tool manifest pins `dotnet-ef` 9.0.23.

```bash
# add a migration after changing entities or DemoDbContext
dotnet tool run dotnet-ef migrations add SomeChange --project Demo.Data --output-dir Migrations

# apply migrations
dotnet tool run dotnet-ef database update --project Demo.Data

# seed demo data (safe to run repeatedly; it skips when data exists)
dotnet run --project Demo.Api -- --seed
```

`--seed` exits without starting the web server. It refuses to run while migrations
are pending and prints the `database update` command to run first.

The design-time factory uses the local demo connection string by default. Override
it with the `ConnectionStrings__DemoDb` environment variable if your database is
somewhere else.

## Configuration

Defaults (see `.env.example`):

| Setting | Value |
| --- | --- |
| Host port | `3306` |
| Database | `demo_api` |
| User / password | `demo` / `demo` |

To change them, copy `.env.example` to `.env`, update `docker-compose.yml` values,
and update the `DemoDb` connection string (`ConnectionStrings__DemoDb` also works
as an environment override).

## Reset the database

```bash
docker compose down -v
docker compose up -d
dotnet ef database update --project Demo.Data
dotnet run --project Demo.Api -- --seed
```

The schema and demo data are recreated only by those explicit commands.
