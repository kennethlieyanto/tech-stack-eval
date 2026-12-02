# Demo.Api

```bash
docker compose up -d
dotnet tool restore
dotnet ef database update --project Demo.Data
dotnet run --project Demo.Seeder
dotnet run --project Demo.Api --launch-profile http
```
